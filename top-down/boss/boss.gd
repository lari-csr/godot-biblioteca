class_name Boss
extends CharacterBody2D
## Chefe com fases. Cada golpe tem um aviso no chão antes:
## - pisão: círculo vermelho onde o jogador estava, depois pula e cai ali;
## - investida: linha na direção do jogador, depois corre (bater na parede atordoa);
## - anel: brilha e solta tiros em volta.
## Fase 1 só pisa; fase 2 também investe; fase 3 usa tudo e mais rápido.
## Acorda quando o jogador entra no territory. O HUD mostra a barra (sinais abaixo).

signal activated
signal phase_changed(phase: int)
signal health_changed(current: int, maximum: int)
signal died
## Golpe forte no chão (a fase treme a câmera).
signal slammed

enum State { SLEEP, WALK, TELEGRAPH, ATTACK, RECOVER, STUN, PHASE }
enum Attack { SLAM, CHARGE, RING }
const STATE_NAMES: Array[String] = ["dormindo", "anda", "avisa", "ataca", "descansa", "atordoado", "muda de fase"]

@export var display_name: String = "Rei Gosma"
## Fração da vida em que muda para a fase 2 e 3.
@export var phase_at: Array[float] = [0.66, 0.33]
## Ataques de cada fase.
@export var phase_attacks: Array = [[Attack.SLAM], [Attack.SLAM, Attack.CHARGE], [Attack.SLAM, Attack.CHARGE, Attack.RING]]
## Tempo de aviso em cada fase.
@export var telegraph_time: Array[float] = [1.0, 0.8, 0.6]
## Tempo andando entre golpes em cada fase.
@export var walk_time: Array[float] = [1.4, 1.1, 0.8]
@export var walk_speed: float = 32.0
@export var charge_speed: float = 260.0
@export var charge_time: float = 0.7
@export var slam_radius: float = 34.0
@export var ring_count: Array[int] = [0, 8, 12]
@export var projectile_scene: PackedScene
@export var projectile_speed: float = 90.0
## Sala do chefe: acorda quando o jogador entra.
@export var territory: Rect2 = Rect2()

var state: State = State.SLEEP
var phase: int = 0
var target: Node2D

var _attack: Attack = Attack.SLAM
var _state_time: float = 0.0
var _aim: Vector2
var _from: Vector2
var _time: float = 0.0
var _last_attack: int = -1
var _second_ring: bool = false

@onready var health: Health = $Health
@onready var status: StatusEffects = $StatusEffects
@onready var _body: Node2D = $Body
@onready var _hurtbox: Hurtbox = $Hurtbox
@onready var _touch: Hitbox = $Touch
@onready var _slam: Hitbox = $Slam
@onready var _charge: Hitbox = $Charge
@onready var _hit_flash: HitFlash = $HitFlash
@onready var _state_label: Label = $StateLabel


func _ready() -> void:
	add_to_group("enemies")
	add_to_group("bosses")
	_hurtbox.hurt.connect(_on_hurt)
	health.changed.connect(func(c: int, m: int) -> void:
		health_changed.emit(c, m)
		_check_phase())
	health.died.connect(_die)
	status.ticked.connect(func(_e: StatusEffectData, _a: int) -> void: _hit_flash.flash())
	_slam.stop()
	_charge.stop()
	_touch.stop()
	_hurtbox.invincible = true
	_set_state(State.SLEEP)


func activate() -> void:
	if state != State.SLEEP:
		return
	_hurtbox.invincible = false
	_touch.start()
	activated.emit()
	_show_text("!!", Color(1, 0.4, 0.3))
	_walk(0.8)


func _physics_process(delta: float) -> void:
	_time += delta
	_state_time -= delta
	if not is_instance_valid(target):
		target = get_tree().get_first_node_in_group("player") as Node2D
		if not target:
			return
	if state == State.SLEEP:
		if not territory.has_area() or territory.has_point(target.global_position):
			if global_position.distance_to(target.global_position) < 200.0:
				activate()
		return
	if status.is_frozen():
		velocity = Vector2.ZERO
		move_and_slide()
		queue_redraw()
		return
	var speed_k := status.speed_mult()
	match state:
		State.WALK:
			var to := target.global_position - global_position
			velocity = to.normalized() * walk_speed * speed_k if to.length() > 24.0 else Vector2.ZERO
			if _state_time <= 0.0:
				_start_telegraph()
		State.TELEGRAPH:
			velocity = Vector2.ZERO
			_body.scale = Vector2.ONE * (1.0 + 0.06 * sin(_time * 30.0))
			if _attack == Attack.CHARGE:
				# Mira até metade do aviso, depois trava.
				if _state_time > telegraph_time[phase] * 0.5:
					_aim = global_position.direction_to(target.global_position)
			if _state_time <= 0.0:
				_body.scale = Vector2.ONE
				_start_attack()
		State.ATTACK:
			_update_attack(delta, speed_k)
		State.RECOVER, State.PHASE:
			velocity = velocity.move_toward(Vector2.ZERO, 600.0 * delta)
			if _state_time <= 0.0:
				_hurtbox.invincible = false
				_walk(walk_time[phase])
		State.STUN:
			velocity = velocity.move_toward(Vector2.ZERO, 600.0 * delta)
			_body.rotation = sin(_time * 20.0) * 0.1
			if _state_time <= 0.0:
				_body.rotation = 0.0
				_walk(walk_time[phase])
	move_and_slide()
	queue_redraw()


func _walk(time: float) -> void:
	_set_state(State.WALK)
	_state_time = time


# --- Golpes ---

func _start_telegraph() -> void:
	var options: Array = phase_attacks[phase]
	var pick: int = options.pick_random()
	if options.size() > 1 and pick == _last_attack:
		pick = options.pick_random()
	_attack = pick as Attack
	_last_attack = pick
	_set_state(State.TELEGRAPH)
	_state_time = telegraph_time[phase]
	_aim = target.global_position if _attack == Attack.SLAM else global_position.direction_to(target.global_position)
	_show_text("!", Color(1, 0.3, 0.25))


func _start_attack() -> void:
	_set_state(State.ATTACK)
	match _attack:
		Attack.SLAM:
			_from = global_position
			_state_time = 0.35
		Attack.CHARGE:
			_state_time = charge_time
			_charge.start()
		Attack.RING:
			_shoot_ring(0.0)
			# Fase 3: um segundo anel, desencontrado.
			_second_ring = phase >= 2
			_state_time = 0.35


func _update_attack(delta: float, speed_k: float) -> void:
	match _attack:
		Attack.SLAM:
			# Pula em arco até o ponto marcado.
			var k := 1.0 - clampf(_state_time / 0.35, 0.0, 1.0)
			global_position = _from.lerp(_aim, k)
			_body.position.y = -sin(k * PI) * 24.0
			velocity = Vector2.ZERO
			if _state_time <= 0.0:
				_body.position.y = 0.0
				_slam.global_position = global_position
				_slam.start()
				Puff.spawn(get_parent(), global_position, Color(0.6, 0.5, 0.45), 12, 30)
				slammed.emit()
				get_tree().create_timer(0.12, false).timeout.connect(_slam.stop)
				_recover(0.6)
			return
		Attack.CHARGE:
			velocity = _aim * charge_speed * speed_k
			if get_slide_collision_count() > 0:
				# Bateu na parede: fica tonto.
				_charge.stop()
				slammed.emit()
				Puff.spawn(get_parent(), global_position + _aim * 10.0, Color(0.7, 0.7, 0.7), 8, 16)
				stun(1.2)
				return
			if _state_time <= 0.0:
				_charge.stop()
				_recover(0.5)
		Attack.RING:
			velocity = Vector2.ZERO
			if _state_time <= 0.0:
				if _second_ring:
					_second_ring = false
					_shoot_ring(PI / maxi(ring_count[phase], 6))
				_recover(0.7)


func _recover(time: float) -> void:
	_set_state(State.RECOVER)
	_state_time = time


func _shoot_ring(offset: float) -> void:
	if not projectile_scene:
		return
	var n: int = maxi(ring_count[phase], 6)
	for i in n:
		var dir := Vector2.from_angle(offset + TAU * i / n)
		var p := projectile_scene.instantiate() as Node2D
		p.global_position = global_position + Vector2(0, -10) + dir * 14.0
		p.set("direction", dir)
		p.set("speed", projectile_speed)
		get_parent().add_child(p)


# --- Dano e fases ---

func _on_hurt(hitbox: Hitbox) -> void:
	_hit_flash.flash()
	health.damage(hitbox.damage)
	if hitbox.effect and not health.is_dead():
		apply_status(hitbox.effect)


func _check_phase() -> void:
	var r := float(health.current) / health.max_health
	var p := 0
	for i in phase_at.size():
		if r <= phase_at[i]:
			p = i + 1
	if p > phase and not health.is_dead():
		phase = p
		# Troca de fase: invencível, ruge e recomeça.
		_slam.stop()
		_charge.stop()
		_body.position.y = 0.0
		_hurtbox.invincible = true
		_set_state(State.PHASE)
		_state_time = 1.0
		_show_text("Fase %d!" % (phase + 1), Color(1, 0.6, 0.3))
		phase_changed.emit(phase)
		slammed.emit()


## Parry ou parede.
func stun(time: float) -> void:
	if health.is_dead() or state == State.PHASE or state == State.SLEEP:
		return
	_slam.stop()
	_charge.stop()
	_body.position.y = 0.0
	_set_state(State.STUN)
	_state_time = time
	_show_text("* *", Color(1, 1, 0.5))


func apply_status(effect: StatusEffectData) -> void:
	status.apply(effect)


func _die() -> void:
	_slam.stop()
	_charge.stop()
	_touch.stop()
	for i in 3:
		Puff.spawn(get_parent(), global_position + Vector2(randf_range(-10, 10), randf_range(-10, 4)), Color(0.85, 0.3, 0.4), 12, 26)
	died.emit()
	queue_free()


# --- Visual ---

func _set_state(s: State) -> void:
	state = s
	_state_label.text = STATE_NAMES[s]


func _show_text(t: String, c: Color) -> void:
	FloatText.spawn(get_parent(), global_position + Vector2(0, -34), t, c)


## Avisos no chão (desenhados atrás do corpo).
func _draw() -> void:
	if state != State.TELEGRAPH:
		return
	var k := 1.0 - clampf(_state_time / telegraph_time[phase], 0.0, 1.0)
	var red := Color(1, 0.2, 0.15)
	match _attack:
		Attack.SLAM:
			var at := to_local(_aim)
			draw_circle(at, slam_radius, Color(red, 0.15))
			draw_circle(at, slam_radius * k, Color(red, 0.35))
			draw_arc(at, slam_radius, 0, TAU, 32, Color(red, 0.9), 1.0)
		Attack.CHARGE:
			var dir := _aim
			var side := dir.orthogonal() * 8.0
			var end := dir * 220.0
			draw_colored_polygon(PackedVector2Array([side, end + side, end - side, -side]), Color(red, 0.12 + 0.2 * k))
			draw_line(Vector2.ZERO, end * k, Color(red, 0.9), 2.0)
		Attack.RING:
			var n: int = maxi(ring_count[phase], 6)
			for i in n:
				var d := Vector2.from_angle(TAU * i / n)
				draw_line(d * 12.0, d * (12.0 + 40.0 * k), Color(1, 0.5, 1, 0.7), 2.0)
