extends CharacterBody2D
## Chefe com 3 fases. Leva dano quando pisam na cabeça; encostar de lado mata.
## Fase 1: anda e pula. Fase 2: também atira em leque. Fase 3: mais rápido e solta
## ondas no chão ao pousar. Treme antes de cada ataque (aviso). A origem fica nos pés.

signal woke
signal health_changed(current: int, maximum: int)
signal phase_changed(phase: int)
signal hurt
signal warned  ## começou o aviso de um ataque
signal fired(projectile: Node2D)
signal slammed  ## pousou de um pulo
signal defeated

enum State { SLEEP, WALK, WINDUP, JUMP, HURT, DEAD }

@export var target: Node2D
@export var projectile_scene: PackedScene
@export var max_health := 6
@export var phase_at: Array[int] = [4, 2]  ## vida em que entra na fase 2 e na 3
@export var wake_range := 320.0

@export_group("Movimento")
@export var walk_speed := 70.0
@export var speed_per_phase := 35.0
@export var walk_time := 1.4
@export var windup_time := 0.55
@export var jump_velocity := 620.0
@export var jump_speed_x := 200.0
@export var gravity := 1400.0

@export_group("Ataques")
@export var shot_speed := 210.0
@export var shots: Array[int] = [1, 3, 5]  ## tiros no leque por fase (a fase 1 só pula)
@export var spread_deg := 50.0
@export var wave_speed := 260.0

@export_group("Dano")
@export var hurt_time := 0.8
@export var stomp_bounce := 620.0
@export var height := 64.0
@export var stomp_margin := 20.0  ## pés do jogador acima disso (do topo) contam como pisão

var health := 0
var phase := 1
var state := State.SLEEP
var _timer := 0.0
var _next_attack := &"jump"
var _airborne := false
var _home := Vector2.ZERO

@onready var _visual: Node2D = $Visual
@onready var _hitbox: Area2D = $Hitbox


func _ready() -> void:
	_home = global_position
	health = max_health
	_hitbox.body_entered.connect(_on_hitbox_body_entered)


## Volta ao começo (o jogador morreu).
func reset() -> void:
	if state == State.DEAD:
		return
	global_position = _home
	velocity = Vector2.ZERO
	health = max_health
	phase = 1
	state = State.SLEEP
	_visual.modulate = Color.WHITE
	_visual.position = Vector2.ZERO
	health_changed.emit(health, max_health)


func is_active() -> bool:
	return state != State.SLEEP and state != State.DEAD


func _physics_process(delta: float) -> void:
	if state == State.DEAD:
		return
	velocity.y = minf(velocity.y + gravity * delta, 900.0)
	_timer -= delta
	_visual.position = Vector2.ZERO
	match state:
		State.SLEEP:
			velocity.x = 0.0
			if target and global_position.distance_to(target.global_position) < wake_range:
				_set_state(State.WALK)
				woke.emit()
				health_changed.emit(health, max_health)
				phase_changed.emit(phase)
		State.WALK:
			velocity.x = _dir_to_target() * (walk_speed + speed_per_phase * (phase - 1))
			if _timer <= 0.0:
				_next_attack = &"jump" if phase == 1 or randf() < 0.5 else &"shoot"
				_set_state(State.WINDUP)
		State.WINDUP:
			velocity.x = 0.0
			_visual.position = Vector2(randf_range(-3, 3), 0)  # treme: aviso
			if _timer <= 0.0:
				_attack()
		State.JUMP:
			if not is_on_floor():
				_airborne = true
			elif _airborne:
				_land()
		State.HURT:
			velocity.x = move_toward(velocity.x, 0.0, 600.0 * delta)
			_visual.modulate.a = 0.4 if fmod(_timer, 0.16) < 0.08 else 1.0
			if _timer <= 0.0:
				_visual.modulate.a = 1.0
				_set_state(State.WALK)
	move_and_slide()
	if velocity.x != 0.0:
		_visual.scale.x = -signf(velocity.x)  # o desenho olha para a esquerda


func _attack() -> void:
	if _next_attack == &"jump":
		velocity = Vector2(_dir_to_target() * jump_speed_x, -jump_velocity)
		_airborne = false
		_set_state(State.JUMP)
	else:
		_shoot_fan()
		_set_state(State.WALK)


func _land() -> void:
	slammed.emit()
	if phase >= 3:
		for dir in [-1.0, 1.0]:
			_spawn(Vector2(dir, 0), wave_speed, global_position + Vector2(dir * 36.0, -10.0))
	_set_state(State.WALK)


func _shoot_fan() -> void:
	var n: int = shots[clampi(phase - 1, 0, shots.size() - 1)]
	var base := (target.global_position + Vector2(0, -16) - _muzzle()).angle()
	for i in n:
		var t := 0.0 if n == 1 else float(i) / (n - 1) - 0.5
		_spawn(Vector2.from_angle(base + deg_to_rad(spread_deg) * t), shot_speed, _muzzle())


func _spawn(dir: Vector2, speed: float, pos: Vector2) -> void:
	if projectile_scene == null:
		return
	var p := projectile_scene.instantiate() as Node2D
	p.set("direction", dir)
	p.set("speed", speed)
	get_parent().add_child(p)
	p.global_position = pos
	fired.emit(p)


func take_hit() -> void:
	if state == State.HURT or state == State.DEAD:
		return
	health -= 1
	health_changed.emit(health, max_health)
	hurt.emit()
	if health <= 0:
		_die()
		return
	var new_phase := 1
	for limit in phase_at:
		if health <= limit:
			new_phase += 1
	if new_phase != phase:
		phase = new_phase
		phase_changed.emit(phase)
	velocity.x = -_dir_to_target() * 150.0
	_set_state(State.HURT)


func _on_hitbox_body_entered(body: Node2D) -> void:
	if state == State.DEAD or state == State.HURT:
		return  # piscando: não machuca nem leva dano
	var vel: Vector2 = body.get("velocity") if "velocity" in body else Vector2.ZERO
	var top := global_position.y - height
	var feet := body.global_position.y - vel.y * 2.0 / Engine.physics_ticks_per_second
	if vel.y > 0.0 and feet < top + stomp_margin:
		if state == State.SLEEP:
			_set_state(State.WALK)
			woke.emit()
		take_hit()
		if body.has_method("bounce"):
			body.call("bounce", stomp_bounce, true)
	elif body.has_method("die"):
		body.call("die")


func _set_state(s: State) -> void:
	state = s
	match s:
		State.WALK:
			_timer = walk_time / (1.0 + 0.3 * (phase - 1))
		State.WINDUP:
			_timer = windup_time
			warned.emit()
		State.HURT:
			_timer = hurt_time


func _die() -> void:
	state = State.DEAD
	$CollisionShape2D.set_deferred("disabled", true)
	_hitbox.set_deferred("monitoring", false)
	defeated.emit()
	var tw := create_tween()
	tw.tween_property(_visual, "scale", Vector2(1.6, 0.2), 0.25)
	tw.tween_property(_visual, "modulate:a", 0.0, 0.6)
	tw.tween_callback(queue_free)


func _dir_to_target() -> float:
	if target == null:
		return 0.0
	var d := target.global_position.x - global_position.x
	return signf(d) if absf(d) > 8.0 else 0.0


func _muzzle() -> Vector2:
	return global_position + Vector2(0, -height * 0.6)
