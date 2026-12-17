class_name Enemy3D
extends CharacterBody3D
## Inimigo: patrulha pontos, vê o alvo, persegue com NavigationAgent3D e ataca de perto.
## Pula nos NavigationLink3D (degrau alto, vão) e desvia dos outros (avoidance).

signal state_changed(state: State)
signal died
signal jumped

enum State { PATROL, CHASE, ATTACK, HURT, DEAD, JUMP }

@export var target: Node3D  ## quem perseguir (o jogador)
@export var patrol_points: Array[Node3D] = []
@export var agent: NavigationAgent3D
@export var model: Node3D
@export var health: Health
@export var hurtbox: Hurtbox
@export var hitbox: Hitbox
@export var life_label: Label3D  ## opcional

@export_group("Movimento")
@export var patrol_speed := 2.0
@export var chase_speed := 4.2
@export var acceleration := 20.0
@export var turn_speed := 8.0
@export var gravity := 20.0
@export var patrol_wait := 1.0

@export_group("Pulo e desvio")
@export var can_jump := true  ## pula quando o caminho passa por um NavigationLink3D
@export var jump_extra_height := 0.6  ## sobe isso acima do ponto de chegada
@export var jump_min_rise := 0.4  ## próximo ponto mais alto que isso pede pulo
@export var jump_reach := 2.5  ## distância máxima (no chão) para pular até o ponto
@export var use_avoidance := true  ## desvia dos outros agentes (NavigationAgent3D.avoidance)
@export var keep_right_angle := 0.6  ## radianos; quanto vira para a direita quando trava de frente

@export_group("Sentidos")
@export var sight_range := 10.0
@export var sight_angle_deg := 70.0  ## metade do campo de visão
@export var notice_range := 2.5  ## percebe mesmo de costas
@export var lose_time := 3.0  ## desiste depois de tanto tempo sem ver
@export var eye_height := 1.5
@export_flags_3d_physics var sight_mask := 1  ## o que bloqueia a visão

@export_group("Ataque")
@export var attack_range := 1.7
@export var windup := 0.4  ## aviso antes do golpe
@export var recover := 0.7
@export var hurt_time := 0.35

var state := State.PATROL
var _patrol_index := 0
var _timer := 0.0
var _unseen := 0.0
var _repath := 0.0
var _knock := Vector3.ZERO
var _struck := false
var _safe := Vector3.ZERO  ## velocidade segura vinda do avoidance
var _after_jump := State.PATROL
var _air := 0.0


func _ready() -> void:
	if hurtbox:
		hurtbox.hurt.connect(_on_hurt)
	if health:
		health.died.connect(_die)
		health.changed.connect(func(_c: int, _m: int) -> void: _update_label())
	_update_label()
	if not patrol_points.is_empty():
		agent.target_position = patrol_points[0].global_position
	agent.avoidance_enabled = use_avoidance
	agent.max_speed = chase_speed
	agent.velocity_computed.connect(func(v: Vector3) -> void: _safe = v)
	agent.link_reached.connect(_on_link_reached)


func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= gravity * delta
	var want := Vector3.ZERO
	match state:
		State.PATROL:
			want = _patrol(delta)
			if _can_see_target():
				_set_state(State.CHASE)
		State.CHASE:
			want = _chase(delta)
		State.ATTACK:
			_attack(delta)
		State.HURT:
			_timer -= delta
			if _timer <= 0.0:
				_set_state(State.CHASE)
		State.DEAD:
			pass
		State.JUMP:
			want = Vector3(velocity.x, 0, velocity.z)  # no ar, mantém o impulso
			_air += delta
			if _air > 0.15 and is_on_floor():
				_set_state(_after_jump)
	if use_avoidance and state != State.JUMP:
		# Pede a velocidade e usa a segura (calculada no frame anterior).
		# Travado de frente com outro: pede um pouco para a direita (os dois desviam).
		var blocked := want.length() > 0.5 and _safe.length() < want.length() * 0.5
		agent.velocity = want.rotated(Vector3.UP, -keep_right_angle) if blocked else want
		want = Vector3(_safe.x, 0, _safe.z) if want.length() > 0.01 else Vector3.ZERO
	var h := Vector3(velocity.x, 0, velocity.z).move_toward(want, acceleration * delta)
	if state == State.JUMP:
		h = Vector3(velocity.x, 0, velocity.z)  # no ar, mantém o impulso do pulo
	_knock = _knock.move_toward(Vector3.ZERO, 25.0 * delta)
	velocity.x = h.x + _knock.x
	velocity.z = h.z + _knock.z
	move_and_slide()
	if want.length() > 0.1:
		_face(want, delta)


func _patrol(delta: float) -> Vector3:
	if patrol_points.is_empty():
		return Vector3.ZERO
	if agent.is_navigation_finished():
		_timer -= delta
		if _timer <= 0.0:
			_patrol_index = (_patrol_index + 1) % patrol_points.size()
			agent.target_position = patrol_points[_patrol_index].global_position
			_timer = patrol_wait
		return Vector3.ZERO
	return _step_on_path(patrol_speed)


func _chase(delta: float) -> Vector3:
	if target == null:
		_set_state(State.PATROL)
		return Vector3.ZERO
	_unseen = 0.0 if _can_see_target() else _unseen + delta
	if _unseen > lose_time:
		_set_state(State.PATROL)
		return Vector3.ZERO
	_repath -= delta
	if _repath <= 0.0:
		agent.target_position = target.global_position
		_repath = 0.2
	if _flat_distance(target.global_position) < attack_range:
		_set_state(State.ATTACK)
		return Vector3.ZERO
	return _step_on_path(chase_speed)


func _attack(delta: float) -> void:
	if target:
		_face(target.global_position - global_position, delta)
	_timer -= delta
	if not _struck and _timer <= recover:
		_struck = true
		hitbox.activate()
	if _timer <= 0.0:
		_set_state(State.CHASE)


func _step_on_path(speed: float) -> Vector3:
	if agent.is_navigation_finished():
		return Vector3.ZERO
	var next := agent.get_next_path_position()
	var d := next - global_position
	# Reforço do link: próximo ponto bem mais alto e perto = pula até ele.
	if state == State.JUMP:
		return Vector3.ZERO
	if can_jump and d.y > jump_min_rise and Vector2(d.x, d.z).length() < jump_reach and is_on_floor():
		jump_to(next)
		return Vector3.ZERO
	d.y = 0.0
	return d.normalized() * speed if d.length() > 0.05 else Vector3.ZERO


func _can_see_target() -> bool:
	if target == null:
		return false
	var dist := _flat_distance(target.global_position)
	if dist > sight_range:
		return false
	var to := target.global_position - global_position
	to.y = 0.0
	var fwd := -model.global_basis.z
	if dist > notice_range and rad_to_deg(fwd.angle_to(to)) > sight_angle_deg:
		return false
	var eye := global_position + Vector3.UP * eye_height
	var q := PhysicsRayQueryParameters3D.create(eye, target.global_position + Vector3.UP * eye_height, sight_mask)
	return get_world_3d().direct_space_state.intersect_ray(q).is_empty()


func _set_state(s: State) -> void:
	if state == State.DEAD:
		return
	state = s
	match s:
		State.ATTACK:
			_timer = windup + recover
			_struck = false
		State.HURT:
			_timer = hurt_time
		State.PATROL:
			_timer = patrol_wait
			if not patrol_points.is_empty():
				agent.target_position = patrol_points[_patrol_index].global_position
		State.CHASE:
			_unseen = 0.0
			_repath = 0.0
	state_changed.emit(s)


## Chegou na entrada de um link: pulo balístico até a saída.
func _on_link_reached(details: Dictionary) -> void:
	if not can_jump or state == State.DEAD or state == State.JUMP or not is_on_floor():
		return
	var to: Vector3 = details.get("link_exit_position", global_position)
	jump_to(to)


## Pula até `to`: sobe até um pouco acima do ponto mais alto e cai lá.
func jump_to(to: Vector3) -> void:
	if state == State.JUMP or state == State.DEAD:
		return  # já pulando (o link e o reforço podem pedir no mesmo frame)
	var dh := to.y - global_position.y
	var apex := maxf(dh, 0.0) + jump_extra_height
	var vy := sqrt(2.0 * gravity * apex)
	var t := vy / gravity + sqrt(2.0 * (apex - dh) / gravity)
	var flat := Vector3(to.x - global_position.x, 0, to.z - global_position.z)
	velocity = flat / t + Vector3.UP * vy
	_after_jump = state if state != State.HURT else State.CHASE
	_air = 0.0
	state = State.JUMP
	state_changed.emit(state)
	jumped.emit()
	_face(flat, 1.0)


func _on_hurt(_amount: int, hit: Hitbox) -> void:
	_knock = hit.push_direction(global_position) * hit.knockback
	if state != State.DEAD and state != State.JUMP:
		_set_state(State.HURT)  # depois do golpe, persegue mesmo sem ver


func _die() -> void:
	_set_state(State.DEAD)
	state = State.DEAD
	collision_layer = 0
	hurtbox.set_deferred("monitorable", false)
	died.emit()
	var t := create_tween()
	t.tween_property(model, "scale", Vector3(1.3, 0.05, 1.3), 0.3)
	t.tween_callback(queue_free)


func _face(dir: Vector3, delta: float) -> void:
	dir.y = 0.0
	if dir.length() < 0.01:
		return
	model.rotation.y = lerp_angle(model.rotation.y, atan2(-dir.x, -dir.z), 1.0 - exp(-turn_speed * delta))


func _flat_distance(p: Vector3) -> float:
	return Vector2(p.x - global_position.x, p.z - global_position.z).length()


func _update_label() -> void:
	if life_label and health:
		life_label.text = "■".repeat(health.current) + "□".repeat(health.max_health - health.current)


# --- Save (a fase chama; o objeto só diz o que guardar) ---

func save_state() -> Dictionary:
	return {"dead": state == State.DEAD, "pos": global_position, "hp": health.current if health else 0}


func load_state(d: Dictionary) -> void:
	if d.get("dead", false):
		queue_free()
		return
	global_position = d.get("pos", global_position)
	velocity = Vector3.ZERO
	if health and d.has("hp"):
		health.set_current(d.hp)
	_set_state(State.PATROL)
