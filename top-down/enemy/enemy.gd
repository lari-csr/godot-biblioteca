class_name Enemy
extends CharacterBody2D
## Inimigo: patrulha por pontos, vê o jogador (distância + linha de visão),
## persegue desviando das paredes (NavigationAgent2D), desiste e volta.
## Com can_shoot, mira e atira de longe. Com pouca vida, pode fugir.
## Com um filho Awareness (furtividade): cone de visão, suspeita, investiga barulhos,
## e pode ser derrotado na hora pelas costas.
## Camada 3 "inimigo"; colide com 1 "mundo" e 4 "caixa". O alvo é o grupo "player".

signal died
## Derrotado com ataque furtivo.
signal backstabbed

enum State { PATROL, CHASE, RETURN, AIM, HURT, INVESTIGATE, FLEE, STUN }
const STATE_NAMES: Array[String] = ["patrulha", "persegue", "volta", "mira", "dano", "investiga", "foge", "atordoado"]
const EYE := Vector2(0, -6)

@export_group("Patrulha")
## Pontos relativos à posição inicial. Vazio: fica parado.
@export var patrol_points: PackedVector2Array = PackedVector2Array()
@export var patrol_speed: float = 35.0
@export var patrol_wait: float = 0.8

@export_group("Visão e perseguição")
@export var can_see: bool = true
@export var sight_range: float = 110.0
@export var chase_speed: float = 60.0
@export var acceleration: float = 500.0
## Tempo sem ver o jogador até desistir.
@export var give_up_time: float = 2.0
## Longe assim do ponto inicial, desiste.
@export var max_chase_distance: float = 300.0
## Área do inimigo (ex.: a sala). Fora dela ele não vê o jogador e não sai atrás.
## Vazia: sem limite. A fase de teste preenche com a sala onde ele começa.
@export var territory: Rect2 = Rect2()

@export_group("Tiro")
@export var can_shoot: bool = false
@export var projectile_scene: PackedScene
@export var shoot_range: float = 140.0
## Tenta manter esta distância do jogador.
@export var keep_distance: float = 70.0
@export var aim_time: float = 0.45
@export var shoot_cooldown: float = 1.4
@export var projectile_speed: float = 120.0

@export_group("Fuga")
## Com esta vida ou menos, foge do jogador (0 = nunca foge).
@export var flee_below: int = 0
@export var flee_speed: float = 70.0
## Longe assim do jogador, para de correr e fica tremendo.
@export var flee_distance: float = 130.0

@export_group("Furtividade")
## Ataque pelas costas derrota na hora (só com Awareness e sem estar em alerta).
@export var can_be_backstabbed: bool = true
@export var investigate_speed: float = 40.0
## Tempo olhando em volta no lugar suspeito.
@export var look_around_time: float = 2.5

@export_group("Dano")
@export var hurt_time: float = 0.25
## 0 = recebe todo o empurrão, 1 = não sai do lugar.
@export_range(0.0, 1.0) var knockback_resistance: float = 0.0

@export_group("Depuração")
@export var show_state: bool = true

var state: State = State.PATROL
var target: Node2D
## Para onde olha (cone de visão e ataque pelas costas).
var facing: Vector2 = Vector2.DOWN
## Componente opcional de furtividade (filho "Awareness").
var awareness: Awareness
## Componente opcional de status (filho "StatusEffects").
var status: StatusEffects

var _home: Vector2
var _patrol_index: int = 0
var _wait: float = 0.0
var _state_time: float = 0.0
var _lost_time: float = 0.0
var _last_seen: Vector2
var _shoot_cd: float = 0.0
var _mark_tween: Tween
var _falling: bool = false
var _look_time: float = 0.0
var _arrived: bool = false
var _time: float = 0.0

@onready var health: Health = $Health
@onready var _agent: NavigationAgent2D = $NavigationAgent2D
@onready var _body: Node2D = $Body
@onready var _eyes: Node2D = $Body/Eyes
@onready var _hurtbox: Hurtbox = $Hurtbox
@onready var _touch: Hitbox = $Hitbox
@onready var _hit_flash: HitFlash = $HitFlash
@onready var _loot: LootDrop = $LootDrop
@onready var _mark: Label = $Mark
@onready var _state_label: Label = $StateLabel


func _ready() -> void:
	add_to_group("enemies")
	_home = global_position
	_last_seen = _home
	_mark.visible = false
	_state_label.visible = show_state
	_hurtbox.hurt.connect(_on_hurt)
	health.died.connect(_die)
	awareness = get_node_or_null("Awareness") as Awareness
	status = get_node_or_null("StatusEffects") as StatusEffects
	if status:
		status.ticked.connect(func(_e: StatusEffectData, _a: int) -> void: _hit_flash.flash())
	if patrol_points.size() > 1:
		facing = (patrol_points[1] - patrol_points[0]).normalized()
	_set_state(State.PATROL)


func _physics_process(delta: float) -> void:
	_time += delta
	_state_time -= delta
	_shoot_cd = maxf(0.0, _shoot_cd - delta)
	if awareness:
		awareness.facing = facing
		awareness.territory = territory
	# Congelado: parado e sem dano de contato.
	var frozen := status != null and status.is_frozen()
	_touch.active = not frozen and state != State.STUN
	if frozen:
		velocity = Vector2.ZERO
		move_and_slide()
		return

	var sees := _sees_target()
	if sees:
		_last_seen = target.global_position

	if _should_flee() and state != State.HURT and state != State.STUN and state != State.FLEE:
		_show_mark("!!")
		_set_state(State.FLEE)

	match state:
		State.PATROL:
			if sees:
				_spot()
			elif _suspicious():
				_start_investigate()
			else:
				_patrol(delta)
		State.CHASE:
			if awareness:
				_lost_time = 0.0 if awareness.state == Awareness.State.ALERT else _lost_time + delta
			else:
				_lost_time = 0.0 if sees else _lost_time + delta
			if _lost_time > give_up_time or global_position.distance_to(_home) > max_chase_distance:
				_show_mark("?")
				if awareness and awareness.state == Awareness.State.SUSPICIOUS:
					_start_investigate()
				else:
					_set_state(State.RETURN)
			elif can_shoot and sees and _shoot_cd <= 0.0 \
					and global_position.distance_to(_last_seen) <= shoot_range:
				_set_state(State.AIM)
				_state_time = aim_time
				_show_mark("!")
			else:
				_chase(sees, delta)
		State.RETURN:
			if sees:
				_spot()
			elif _suspicious():
				_start_investigate()
			elif _walk_to(_home, patrol_speed, delta):
				_set_state(State.PATROL)
		State.INVESTIGATE:
			_investigate(sees, delta)
		State.AIM:
			_steer(Vector2.ZERO, delta)
			_body.scale = Vector2.ONE * (1.0 + 0.15 * sin(_state_time * 40.0))
			if _state_time <= 0.0:
				_body.scale = Vector2.ONE
				_shoot()
				_shoot_cd = shoot_cooldown
				_set_state(State.CHASE)
		State.FLEE:
			_flee(delta)
		State.STUN:
			velocity = velocity.move_toward(Vector2.ZERO, 600.0 * delta)
			_body.rotation = sin(_time * 25.0) * 0.15
			if _state_time <= 0.0:
				_body.rotation = 0.0
				_mark.visible = false
				_lost_time = 0.0
				_set_state(State.CHASE if can_see else State.PATROL)
		State.HURT:
			velocity = velocity.move_toward(Vector2.ZERO, 600.0 * delta)
			if _state_time <= 0.0:
				# Quem apanha passa a perseguir (se enxerga).
				_lost_time = 0.0
				if _should_flee():
					_set_state(State.FLEE)
				else:
					_set_state(State.CHASE if can_see else State.PATROL)

	move_and_slide()
	if state == State.FLEE and is_instance_valid(target):
		# Fugindo: olha para o jogador.
		facing = global_position.direction_to(target.global_position)
	elif velocity.length() > 5.0:
		facing = facing.slerp(velocity.normalized(), minf(1.0, delta * 10.0)).normalized()
	_eyes.position = facing * 1.5


# --- Movimento ---

func _patrol(delta: float) -> void:
	if patrol_points.is_empty():
		_walk_to(_home, patrol_speed, delta)
		return
	if _wait > 0.0:
		_wait -= delta
		_steer(Vector2.ZERO, delta)
		return
	if _walk_to(_home + patrol_points[_patrol_index], patrol_speed, delta):
		_patrol_index = (_patrol_index + 1) % patrol_points.size()
		_wait = patrol_wait


func _chase(sees: bool, delta: float) -> void:
	var dist := global_position.distance_to(_last_seen)
	if can_shoot and sees:
		# Atirador: foge se o jogador chega perto, para se está no alcance.
		if dist < keep_distance:
			_steer((global_position - _last_seen).normalized() * chase_speed, delta)
			return
		if dist < shoot_range * 0.8:
			_steer(Vector2.ZERO, delta)
			return
	_walk_to(_last_seen, chase_speed, delta)


## Anda pelo caminho do NavigationAgent2D. Devolve true ao chegar.
func _walk_to(point: Vector2, speed: float, delta: float) -> bool:
	if global_position.distance_to(point) < 4.0:
		_steer(Vector2.ZERO, delta)
		return true
	if _agent.target_position.distance_to(point) > 2.0:
		_agent.target_position = point
	var next := _agent.get_next_path_position()
	var dir := global_position.direction_to(next)
	if next.distance_to(global_position) < 0.5:
		dir = global_position.direction_to(point)
	_steer(dir * speed, delta)
	return false


func _steer(desired: Vector2, delta: float) -> void:
	if status:
		desired *= status.speed_mult()
	velocity = velocity.move_toward(desired, acceleration * delta)


# --- Visão ---

## Sem Awareness: vê na hora. Com Awareness: só "vê" quando está em alerta.
func _sees_target() -> bool:
	if awareness:
		target = awareness.target
		return awareness.sees and awareness.state == Awareness.State.ALERT
	return _can_see_target()


func _suspicious() -> bool:
	return awareness != null and awareness.state == Awareness.State.SUSPICIOUS


func _can_see_target() -> bool:
	if not can_see:
		return false
	if not is_instance_valid(target):
		# O jogador pode entrar no grupo depois do _ready do inimigo.
		target = get_tree().get_first_node_in_group("player") as Node2D
		if not target:
			return false
	if target.has_method("is_hidden") and target.is_hidden():
		return false
	if territory.has_area() and not territory.has_point(target.global_position):
		return false
	if global_position.distance_to(target.global_position) > sight_range:
		return false
	# Linha de visão: um raio contra a camada 1 "mundo".
	var query := PhysicsRayQueryParameters2D.create(global_position + EYE, target.global_position + EYE, 1)
	return get_world_2d().direct_space_state.intersect_ray(query).is_empty()


func _spot() -> void:
	_lost_time = 0.0
	_show_mark("!")
	_set_state(State.CHASE)


# --- Investigar (furtividade) ---

func _start_investigate() -> void:
	_look_time = look_around_time
	_arrived = false
	_show_mark("?")
	_set_state(State.INVESTIGATE)


func _investigate(sees: bool, delta: float) -> void:
	if sees:
		_spot()
		return
	if not awareness or awareness.state == Awareness.State.CALM:
		_set_state(State.RETURN)
		return
	var spot := awareness.interest
	if territory.has_area():
		spot = spot.clamp(territory.position + Vector2(8, 8), territory.end - Vector2(8, 8))
	if not _arrived:
		# Ouviu outro barulho? Vai até o lugar novo.
		_arrived = _walk_to(spot, investigate_speed, delta) or _agent.is_navigation_finished()
		return
	if spot.distance_to(global_position) > 24.0:
		_arrived = false
		_look_time = look_around_time
		return
	# Chegou: olha para os lados.
	_steer(Vector2.ZERO, delta)
	_look_time -= delta
	facing = facing.rotated(sin(_time * 2.5) * delta * 2.0)
	if _look_time <= 0.0:
		awareness.calm_down()
		_set_state(State.RETURN)


# --- Fuga ---

func _should_flee() -> bool:
	return flee_below > 0 and health.current <= flee_below and not health.is_dead() \
		and is_instance_valid(_player())


func _player() -> Node2D:
	if not is_instance_valid(target):
		target = get_tree().get_first_node_in_group("player") as Node2D
	return target


func _flee(delta: float) -> void:
	var p := _player()
	var away := p.global_position.direction_to(global_position)
	var dist := p.global_position.distance_to(global_position)
	if dist > flee_distance:
		# Longe: para e treme.
		_steer(Vector2.ZERO, delta)
		_body.position.x = sin(_time * 40.0) * 0.6
		return
	_body.position.x = 0.0
	# Entre algumas direções sem parede, vai para a mais longe do jogador.
	var best := global_position + away * 40.0
	var best_d := -1.0
	for i in 7:
		var dir := away.rotated((i - 3) * 0.45)
		var cand := global_position + dir * 40.0
		if territory.has_area():
			cand = cand.clamp(territory.position + Vector2(20, 20), territory.end - Vector2(20, 20))
		var q := PhysicsRayQueryParameters2D.create(global_position, cand, 1)
		if not get_world_2d().direct_space_state.intersect_ray(q).is_empty():
			continue
		var d := cand.distance_to(p.global_position)
		if d > best_d:
			best_d = d
			best = cand
	_walk_to(best, flee_speed, delta)


# --- Tiro ---

func _shoot() -> void:
	if not projectile_scene or not is_instance_valid(target):
		return
	var p := projectile_scene.instantiate() as Node2D
	var dir := (global_position + EYE).direction_to(target.global_position + EYE)
	p.global_position = global_position + EYE + dir * 8.0
	p.set("direction", dir)
	p.set("speed", projectile_speed)
	get_parent().add_child(p)


# --- Dano, atordoar e status ---

func _on_hurt(hitbox: Hitbox) -> void:
	_hit_flash.flash()
	if _is_backstab(hitbox.source()):
		Puff.spawn(get_parent(), global_position, Color(1, 1, 0.6), 10, 20)
		FloatText.spawn(get_parent(), global_position + Vector2(0, -24), "Furtivo!", Color(1, 0.9, 0.4))
		backstabbed.emit()
		health.damage(health.current)
		return
	health.damage(hitbox.damage)
	if health.is_dead():
		return
	if hitbox.effect:
		apply_status(hitbox.effect)
	var dir := hitbox.knockback_origin().direction_to(global_position)
	velocity = dir * hitbox.knockback * (1.0 - knockback_resistance)
	_body.scale = Vector2.ONE
	_last_seen = hitbox.knockback_origin()
	if territory.has_area():
		_last_seen = _last_seen.clamp(territory.position, territory.end)
	if awareness:
		awareness.alert(_last_seen)
	if state != State.STUN:
		_set_state(State.HURT)
		_state_time = hurt_time


## Pelas costas, sem estar em alerta, com Awareness.
func _is_backstab(src: Node2D) -> bool:
	if not can_be_backstabbed or not awareness or not is_instance_valid(src) or not src.is_in_group("player"):
		return false
	if awareness.state == Awareness.State.ALERT or state == State.CHASE:
		return false
	return facing.dot(global_position.direction_to(src.global_position)) < -0.2


## Parry do jogador chama isto.
func stun(time: float) -> void:
	if health.is_dead():
		return
	_set_state(State.STUN)
	_state_time = time
	velocity = Vector2.ZERO
	_body.scale = Vector2.ONE
	_show_mark("* *", time)


func apply_status(effect: StatusEffectData) -> void:
	if status:
		status.apply(effect)


## Chamado pelo buraco: encolhe girando e some (sem soltar item).
func fall_into_pit() -> void:
	if _falling:
		return
	_falling = true
	set_physics_process(false)
	_hurtbox.invincible = true
	$Hitbox.set_deferred("monitorable", false)
	var tw := create_tween()
	tw.tween_property(_body, "scale", Vector2(0.1, 0.1), 0.35).set_ease(Tween.EASE_IN)
	tw.parallel().tween_property(_body, "rotation", 4.0, 0.35)
	tw.tween_callback(func() -> void:
		died.emit()
		queue_free())


func _die() -> void:
	Puff.spawn(get_parent(), global_position, Color(0.95, 0.4, 0.45), 8, 16)
	_loot.drop(global_position, get_parent())
	died.emit()
	queue_free()


# --- Visual ---

func _set_state(new_state: State) -> void:
	state = new_state
	_state_label.text = STATE_NAMES[state]


func _show_mark(text: String, time: float = 0.7) -> void:
	_mark.text = text
	_mark.visible = true
	if _mark_tween:
		_mark_tween.kill()
	_mark_tween = create_tween()
	_mark_tween.tween_interval(time)
	_mark_tween.tween_callback(_mark.hide)
