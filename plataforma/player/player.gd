class_name Player
extends CharacterBody2D
## Jogador de plataforma com máquina de estados (enum + match).
## Cada habilidade liga e desliga no Inspetor, nos grupos abaixo.
## A origem do nó fica nos pés.

signal state_changed(old_state: State, new_state: State)
signal jumped
signal landed(impact_speed: float)
signal died

enum State { IDLE, RUN, JUMP, FALL, WALL, DASH, CLIMB }
const STATE_NAMES: Array[String] = ["parado", "correndo", "pulando", "caindo", "na parede", "dash", "escada"]

@export_group("Andar")
@export var max_speed := 280.0
@export var use_acceleration := true ## Desligado: arranca e para seco.
@export var acceleration := 2000.0
@export var deceleration := 2600.0
@export var air_acceleration := 1500.0
@export var air_deceleration := 900.0

@export_group("Pulo")
@export var jump_height := 120.0 ## Altura máxima, em pixels.
@export var time_to_peak := 0.38 ## Segundos até o topo do pulo.
@export var variable_jump := true ## Soltar o botão cedo = pulo mais baixo.
@export_range(0.0, 1.0) var jump_cut := 0.45 ## Quanto da velocidade de subida sobra ao soltar.
@export var coyote_enabled := true
@export var coyote_time := 0.1 ## Ainda pula logo depois de sair da beirada.
@export var buffer_enabled := true
@export var jump_buffer_time := 0.12 ## Aperto antecipado vale ao tocar o chão.

@export_group("Queda")
@export var heavy_fall := true ## Gravidade maior na descida.
@export var time_to_land := 0.28 ## Segundos do topo ao chão com heavy_fall ligado.
@export var max_fall_speed := 700.0

@export_group("Pulo duplo")
@export var double_jump_enabled := true
@export var air_jumps := 1
@export var air_jump_height := 90.0

@export_group("Parede")
@export var wall_enabled := true ## Deslizar e pular na parede.
@export var wall_slide_speed := 100.0
@export var wall_jump_height := 100.0
@export var wall_jump_push := 300.0
@export var wall_jump_lock := 0.15 ## Tempo sem controle horizontal depois do pulo na parede.

@export_group("Dash")
@export var dash_enabled := true
@export var dash_speed := 900.0
@export var dash_time := 0.16
@export var dash_cooldown := 0.25
@export var dash_eight_directions := true
@export var air_dashes := 1 ## Dashes no ar antes de tocar o chão de novo.

@export_group("Escada")
@export var ladder_enabled := true
@export var climb_speed := 140.0
@export_flags_2d_physics var ladder_layer := 16 ## Camada das áreas de escada (grupo "ladder").

@export_group("Plataforma vazada")
@export var drop_through_enabled := true ## Apertar para baixo desce da plataforma.
@export_flags_2d_physics var one_way_layer := 4 ## Camada das plataformas vazadas.
@export var drop_time := 0.2

@export_group("Sensação")
@export var squash_stretch := true
@export var jump_stretch := Vector2(0.7, 1.3)
@export var land_squash := Vector2(1.35, 0.7)
@export var scale_return_speed := 14.0
@export var landing_dust := true
@export var dash_trail := true
@export var show_state := true ## Mostra o nome do estado acima do jogador.

var state: State = State.IDLE
var facing := 1.0

var jump_gravity: float:
	get: return 2.0 * jump_height / (time_to_peak * time_to_peak)
var fall_gravity: float:
	get: return 2.0 * jump_height / (time_to_land * time_to_land) if heavy_fall else jump_gravity
var jump_velocity: float:
	get: return -2.0 * jump_height / time_to_peak

var _axis := Vector2.ZERO
var _jump_pressed := false
var _dash_pressed := false
## Tipo do último pulo: &"ground", &"air" ou &"wall" (para som e efeitos).
var last_jump_kind := &"ground"
var _coyote := 0.0
var _buffer := 0.0
var _wall_coyote := 0.0
var _wall_lock := 0.0
var _wall_normal_x := 0.0
var _air_jumps_left := 0
var _dashes_left := 0
var _dash_timer := 0.0
var _dash_cooldown := 0.0
var _dash_dir := Vector2.RIGHT
var _trail_timer := 0.0
var _drop_timer := 0.0
var _can_cut := false
var _dead := false
var _base_mask := 0
var _base_color := Color.WHITE

@onready var _visual: Node2D = $Visual
@onready var _body: Polygon2D = $Visual/Body
@onready var _face: Node2D = $Visual/Face
@onready var _shape: CollisionShape2D = $CollisionShape2D
@onready var _dust: CPUParticles2D = $Dust
@onready var _burst: CPUParticles2D = $DeathBurst
@onready var _state_label: Label = $StateLabel


func _ready() -> void:
	_base_mask = collision_mask
	_base_color = _body.color
	_air_jumps_left = air_jumps
	_dashes_left = air_dashes
	_state_label.text = STATE_NAMES[state]


func _physics_process(delta: float) -> void:
	if _dead:
		return
	_read_input(delta)
	match state:
		State.IDLE, State.RUN:
			_state_ground(delta)
		State.JUMP, State.FALL:
			_state_air(delta)
		State.WALL:
			_state_wall(delta)
		State.DASH:
			_state_dash(delta)
		State.CLIMB:
			_state_climb()
	# Plataformas vazadas ficam "desligadas" enquanto desce ou sobe a escada.
	collision_mask = _base_mask & ~one_way_layer if _drop_timer > 0.0 else _base_mask
	var was_on_floor := is_on_floor()
	var impact := velocity.y
	move_and_slide()
	if not was_on_floor and is_on_floor():
		_on_landed(impact)
	_check_transitions()
	_update_visual(delta)


# --- Entrada e timers ---

func _read_input(delta: float) -> void:
	_axis = Vector2(Input.get_axis("move_left", "move_right"), Input.get_axis("move_up", "move_down"))
	_jump_pressed = Input.is_action_just_pressed("jump")
	_dash_pressed = Input.is_action_just_pressed("dash")
	_coyote -= delta
	_wall_coyote -= delta
	_wall_lock -= delta
	_dash_cooldown -= delta
	_drop_timer -= delta
	_buffer -= delta
	if _jump_pressed:
		_buffer = jump_buffer_time if buffer_enabled else 0.0
	if _axis.x != 0.0 and state != State.DASH and state != State.WALL and _wall_lock <= 0.0:
		facing = signf(_axis.x)


func _wants_jump() -> bool:
	return _jump_pressed or _buffer > 0.0


# --- Estados ---

func _state_ground(delta: float) -> void:
	_air_jumps_left = air_jumps
	_dashes_left = air_dashes
	_move_x(delta, acceleration, deceleration)
	velocity.y += fall_gravity * delta
	if _try_ladder():
		return
	if _wants_jump():
		_jump()
		return
	if _try_dash():
		return
	if drop_through_enabled and Input.is_action_just_pressed("move_down"):
		_drop_timer = drop_time
	_set_state(State.RUN if _axis.x != 0.0 or absf(velocity.x) > 5.0 else State.IDLE)


func _state_air(delta: float) -> void:
	if _wall_lock <= 0.0:
		_move_x(delta, air_acceleration, air_deceleration)
	_apply_gravity(delta)
	# Pulo variável: sem o botão segurado, corta a subida uma vez.
	if _can_cut and velocity.y < 0.0 and not Input.is_action_pressed("jump"):
		if variable_jump:
			velocity.y *= jump_cut
		_can_cut = false
	if _try_ladder():
		return
	if _try_dash():
		return
	if _wants_jump():
		var wall_x := _wall_contact()
		if coyote_enabled and _coyote > 0.0:
			_jump()
			return
		if wall_enabled and _wall_coyote > 0.0:
			_wall_jump(_wall_normal_x)
			return
		if wall_enabled and wall_x != 0.0:
			_wall_jump(wall_x)
			return
		if _jump_pressed and double_jump_enabled and _air_jumps_left > 0:
			_air_jump()
			return
	_set_state(State.JUMP if velocity.y < 0.0 else State.FALL)


func _state_wall(delta: float) -> void:
	_apply_gravity(delta)
	velocity.y = minf(velocity.y, wall_slide_speed)
	velocity.x = -_wall_normal_x * 30.0 # encosta na parede para continuar em contato
	if _wants_jump():
		_wall_jump(_wall_normal_x)
		return
	if _try_dash():
		return
	_try_ladder()


func _state_dash(delta: float) -> void:
	velocity = _dash_dir * dash_speed
	_dash_timer -= delta
	if dash_trail:
		_trail_timer -= delta
		if _trail_timer <= 0.0:
			_trail_timer = 0.03
			_spawn_afterimage()
	if _dash_timer <= 0.0:
		velocity = _dash_dir * max_speed
		if velocity.y < 0.0:
			velocity.y *= 0.5
		_set_state(State.FALL)


func _state_climb() -> void:
	velocity = Vector2(0.0, _axis.y * climb_speed)
	_drop_timer = drop_time
	if _wants_jump():
		velocity.x = _axis.x * max_speed
		_jump()
		return
	if _try_dash():
		return
	if _find_ladder() == null:
		if velocity.y < 0.0:
			_drop_timer = 0.0 # saiu pelo topo: volta a pisar na plataforma vazada
		velocity.y = 0.0
		_set_state(State.FALL)


func _check_transitions() -> void:
	match state:
		State.IDLE, State.RUN:
			if not is_on_floor():
				_coyote = coyote_time if coyote_enabled else 0.0
				_set_state(State.FALL)
		State.JUMP, State.FALL:
			if is_on_floor():
				_set_state(State.IDLE)
			elif wall_enabled and velocity.y > 0.0 and is_on_wall_only() \
					and _axis.x != 0.0 and signf(_axis.x) == -signf(get_wall_normal().x):
				_wall_normal_x = signf(get_wall_normal().x)
				_air_jumps_left = air_jumps
				facing = -_wall_normal_x
				_set_state(State.WALL)
		State.WALL:
			if is_on_floor():
				_set_state(State.IDLE)
			elif not wall_enabled or not is_on_wall() or _axis.x * _wall_normal_x >= 0.0:
				_wall_coyote = coyote_time
				_set_state(State.FALL)
		State.CLIMB:
			if is_on_floor() and _axis.y > 0.0:
				_set_state(State.IDLE)


# --- Ações ---

func _move_x(delta: float, accel: float, decel: float) -> void:
	var target := _axis.x * max_speed
	if not use_acceleration:
		velocity.x = target
		return
	var speeding_up := _axis.x != 0.0 and (velocity.x == 0.0 or signf(velocity.x) == signf(_axis.x)) \
			and absf(velocity.x) <= max_speed
	velocity.x = move_toward(velocity.x, target, (accel if speeding_up else decel) * delta)


func _apply_gravity(delta: float) -> void:
	var g := jump_gravity if velocity.y < 0.0 else fall_gravity
	velocity.y = minf(velocity.y + g * delta, max_fall_speed)


func _jump() -> void:
	velocity.y = jump_velocity
	last_jump_kind = &"ground"
	if landing_dust and is_on_floor():
		_dust.restart()
	_after_jump()


func _air_jump() -> void:
	velocity.y = -sqrt(2.0 * jump_gravity * air_jump_height)
	_air_jumps_left -= 1
	last_jump_kind = &"air"
	_after_jump()


func _wall_jump(normal_x: float) -> void:
	velocity = Vector2(normal_x * wall_jump_push, -sqrt(2.0 * jump_gravity * wall_jump_height))
	facing = normal_x
	_wall_lock = wall_jump_lock
	last_jump_kind = &"wall"
	_after_jump()


func _after_jump() -> void:
	_buffer = 0.0
	_jump_pressed = false
	_coyote = 0.0
	_wall_coyote = 0.0
	_can_cut = true
	_stretch()
	_set_state(State.JUMP)
	jumped.emit()


func _try_dash() -> bool:
	if not dash_enabled or not _dash_pressed or _dash_cooldown > 0.0 or _dashes_left <= 0:
		return false
	var dir := Vector2(signf(_axis.x), signf(_axis.y) if dash_eight_directions else 0.0)
	if is_on_floor() and dir.y > 0.0:
		dir.y = 0.0
	if dir == Vector2.ZERO:
		dir.x = facing
	_dash_dir = dir.normalized()
	if _dash_dir.x != 0.0:
		facing = signf(_dash_dir.x)
	_dashes_left -= 1
	_dash_timer = dash_time
	_dash_cooldown = dash_cooldown + dash_time
	_trail_timer = 0.0
	_can_cut = false
	_set_state(State.DASH)
	return true


func _try_ladder() -> bool:
	if not ladder_enabled or absf(_axis.y) < 0.5:
		return false
	var ladder := _find_ladder()
	if ladder == null:
		return false
	var top := ladder.global_position.y
	if _axis.y < 0.0 and global_position.y <= top + 2.0:
		return false # já está em cima da escada
	if _axis.y > 0.0 and is_on_floor() and global_position.y > top + 8.0:
		return false # no chão, embaixo da escada
	global_position.x = ladder.global_position.x
	velocity = Vector2.ZERO
	_drop_timer = drop_time # já atravessa a plataforma vazada neste frame
	_air_jumps_left = air_jumps
	_dashes_left = air_dashes
	_set_state(State.CLIMB)
	return true


## Escada encostada no corpo (Area2D no grupo "ladder", origem no topo).
func _find_ladder() -> Area2D:
	var q := PhysicsShapeQueryParameters2D.new()
	q.shape = _shape.shape
	q.transform = _shape.global_transform
	q.collision_mask = ladder_layer
	q.collide_with_areas = true
	q.collide_with_bodies = false
	for hit in get_world_2d().direct_space_state.intersect_shape(q, 4):
		var c: Object = hit.collider
		if c is Area2D and (c as Area2D).is_in_group("ladder"):
			return c
	return null


## Normal da parede encostada (-1, 1) ou 0.
func _wall_contact() -> float:
	for dir: float in [-1.0, 1.0]:
		if test_move(global_transform, Vector2(dir * 6.0, 0.0)):
			return -dir
	return 0.0


func _set_state(new_state: State) -> void:
	if new_state == state:
		return
	var old := state
	state = new_state
	_state_label.text = STATE_NAMES[state]
	state_changed.emit(old, new_state)


# --- Sensação ---

func _stretch() -> void:
	if squash_stretch:
		_visual.scale = jump_stretch


func _on_landed(impact: float) -> void:
	landed.emit(impact)
	if squash_stretch:
		_visual.scale = Vector2.ONE.lerp(land_squash, clampf(impact / max_fall_speed, 0.3, 1.0))
	if landing_dust and impact > 150.0:
		_dust.restart()


func _update_visual(delta: float) -> void:
	if squash_stretch:
		_visual.scale = _visual.scale.lerp(Vector2.ONE, 1.0 - exp(-scale_return_speed * delta))
	else:
		_visual.scale = Vector2.ONE
	_face.scale.x = facing
	# Mais escuro quando o dash está gasto.
	_body.color = _base_color.darkened(0.35) if dash_enabled and _dashes_left <= 0 else _base_color
	_state_label.visible = show_state


func _spawn_afterimage() -> void:
	var ghost := Polygon2D.new()
	ghost.polygon = _body.polygon
	ghost.color = Color(_base_color, 0.5)
	get_parent().add_child(ghost)
	ghost.global_transform = _body.global_transform
	var tw := ghost.create_tween()
	tw.tween_property(ghost, "modulate:a", 0.0, 0.25)
	tw.tween_callback(ghost.queue_free)


# --- Usado por molas, inimigos, espinhos e pela fase ---

## Joga para cima (mola, pisar em inimigo). can_cut = soltar o pulo encurta.
func bounce(strength: float, can_cut := false) -> void:
	if _dead:
		return
	velocity.y = -strength
	_air_jumps_left = air_jumps
	_dashes_left = air_dashes
	_coyote = 0.0
	_stretch()
	_set_state(State.JUMP)
	_can_cut = can_cut


func die() -> void:
	if _dead:
		return
	_dead = true
	velocity = Vector2.ZERO
	_visual.visible = false
	_state_label.visible = false
	_burst.restart()
	died.emit()


func respawn(pos: Vector2) -> void:
	global_position = pos
	velocity = Vector2.ZERO
	_dead = false
	_visual.visible = true
	_visual.scale = Vector2.ONE
	_drop_timer = 0.0
	_buffer = 0.0
	_set_state(State.IDLE)


func is_dead() -> bool:
	return _dead
