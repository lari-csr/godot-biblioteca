class_name Player3D
extends CharacterBody3D
## Personagem 3D: anda relativo à câmera, gira suave, pula (coyote + buffer),
## corre, agacha, sobe degraus baixos, empurra RigidBody3D e ataca de perto.
## Rampas: propriedades floor_* do corpo.

signal jumped
signal landed
signal crouch_changed(crouched: bool)
signal attacked
signal footstep  ## a cada `step_distance` andando no chão

@export var camera_rig: CameraRig  ## opcional: sem ele, anda relativo ao mundo
@export var model: Node3D  ## parte visual que gira
@export var camera_target: Node3D  ## ponto que a câmera segue (olhos)
@export var collision: CollisionShape3D  ## precisa ser CapsuleShape3D

@export_group("Andar")
@export var walk_speed := 4.5
@export var run_speed := 8.0
@export var crouch_speed := 2.2
@export var acceleration := 40.0
@export var air_acceleration := 10.0
@export var turn_speed := 12.0  ## quanto maior, mais rápido o modelo vira

@export_group("Pulo")
@export var jump_height := 1.3  ## metros
@export var time_to_peak := 0.38  ## segundos subindo
@export var time_to_land := 0.28  ## segundos caindo (menor = queda mais pesada)
@export var coyote_time := 0.12  ## ainda pula logo depois de sair da borda
@export var jump_buffer := 0.12  ## aperto antes de tocar o chão vale
@export var max_fall_speed := 30.0

@export_group("Agachar")
@export var stand_height := 1.8
@export var crouch_height := 1.1
@export var stand_eye := 1.6
@export var crouch_eye := 1.0

@export_group("Degraus")
@export var step_height := 0.35  ## degrau mais alto que sobe sem pular
@export var step_min_forward := 0.15  ## avanço mínimo ao testar o degrau

@export_group("Passos")
@export var step_distance := 1.6  ## metros entre um passo e outro (som)

@export_group("Empurrar")
@export var push_mass := 20.0  ## até essa massa empurra na velocidade cheia
@export var push_strength := 0.5  ## 0..1: quão rápido a caixa acompanha

@export_group("Combate (opcional)")
@export var health: Health
@export var hurtbox: Hurtbox
@export var hitbox: Hitbox
@export var swing: Node3D  ## visual do golpe
@export var interactor: Interactor  ## se estiver carregando, não ataca
@export var attack_cooldown := 0.45

@export_group("Tremor da câmera")
@export var hurt_shake := 0.6
@export var land_shake_speed := 12.0  ## queda acima disso treme ao pousar

var _coyote := 0.0
var _buffer := 0.0
var _crouched := false
var _shape: CapsuleShape3D
var _move_dir := Vector3.ZERO
var _knock := Vector3.ZERO
var _attack_ready_at := 0
var _fall_speed := 0.0
var _step_dist := 0.0


func _ready() -> void:
	# cópia própria da forma: agachar não afeta outras instâncias
	_shape = (collision.shape as CapsuleShape3D).duplicate()
	collision.shape = _shape
	_apply_height(stand_height)
	if hurtbox:
		hurtbox.hurt.connect(_on_hurt)
	if swing:
		swing.visible = false


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("attack"):
		attack()


func _physics_process(delta: float) -> void:
	var was_on_floor := is_on_floor()
	_coyote = coyote_time if was_on_floor else _coyote - delta
	_buffer = jump_buffer if Input.is_action_just_pressed("jump") else _buffer - delta
	_update_crouch()

	# gravidade: mais forte na queda ou se soltar o pulo cedo
	if not was_on_floor:
		var rising := velocity.y > 0.0 and Input.is_action_pressed("jump")
		var g := _gravity_up() if rising else _gravity_down()
		velocity.y = maxf(velocity.y - g * delta, -max_fall_speed)

	if _buffer > 0.0 and _coyote > 0.0 and not _crouched:
		velocity.y = 2.0 * jump_height / time_to_peak
		_buffer = 0.0
		_coyote = 0.0
		jumped.emit()

	_move_dir = _input_direction()
	var accel := acceleration if was_on_floor else air_acceleration
	var h := Vector3(velocity.x, 0.0, velocity.z).move_toward(_move_dir * _current_speed(), accel * delta)
	_knock = _knock.move_toward(Vector3.ZERO, 25.0 * delta)
	velocity.x = h.x + _knock.x
	velocity.z = h.z + _knock.z

	if was_on_floor and velocity.y <= 0.0 and _try_step_up(h * delta):
		velocity.y = 0.0
		apply_floor_snap()
	else:
		move_and_slide()
		_push_bodies(_move_dir * _current_speed())

	if is_on_floor() and not was_on_floor:
		if camera_rig and _fall_speed > land_shake_speed:
			camera_rig.shake(clampf((_fall_speed - land_shake_speed) / 10.0, 0.2, 0.7))
		landed.emit()
	_fall_speed = -velocity.y if not is_on_floor() else 0.0
	if is_on_floor():
		_step_dist += Vector2(velocity.x, velocity.z).length() * delta
		if _step_dist >= step_distance:
			_step_dist = 0.0
			footstep.emit()
	_update_visuals(delta)


## Golpe curto na frente do modelo (usa o Hitbox).
func attack() -> void:
	if hitbox == null or Time.get_ticks_msec() < _attack_ready_at:
		return
	if interactor and interactor.is_holding():
		return
	_attack_ready_at = Time.get_ticks_msec() + int(attack_cooldown * 1000.0)
	hitbox.activate()
	if swing:
		swing.visible = true
		swing.rotation.y = deg_to_rad(60.0)
		var t := create_tween()
		t.tween_property(swing, "rotation:y", deg_to_rad(-60.0), hitbox.active_time)
		t.tween_callback(swing.hide)
	attacked.emit()


func is_crouched() -> bool:
	return _crouched


## Texto curto do estado atual (para o HUD).
func state_text() -> String:
	if not is_on_floor():
		return "no ar"
	var speed := Vector2(velocity.x, velocity.z).length()
	if _crouched:
		return "agachado"
	if speed > walk_speed + 0.5:
		return "correndo"
	return "andando" if speed > 0.2 else "parado"


func _gravity_up() -> float:
	return 2.0 * jump_height / (time_to_peak * time_to_peak)


func _gravity_down() -> float:
	return 2.0 * jump_height / (time_to_land * time_to_land)


func _input_direction() -> Vector3:
	var v := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var yaw := camera_rig.get_yaw() if camera_rig else 0.0
	return Basis(Vector3.UP, yaw) * Vector3(v.x, 0.0, v.y)


func _current_speed() -> float:
	if _crouched:
		return crouch_speed
	return run_speed if Input.is_action_pressed("run") else walk_speed


# --- Agachar ---

func _update_crouch() -> void:
	var want := Input.is_action_pressed("crouch")
	if want and not _crouched:
		_set_crouched(true)
	elif not want and _crouched and _can_stand():
		_set_crouched(false)


func _can_stand() -> bool:
	# testa se a cápsula agachada pode crescer para cima
	return not test_move(global_transform, Vector3.UP * (stand_height - crouch_height))


func _set_crouched(value: bool) -> void:
	_crouched = value
	_apply_height(crouch_height if value else stand_height)
	crouch_changed.emit(value)


func _apply_height(height: float) -> void:
	_shape.height = height
	collision.position.y = height * 0.5


# --- Empurrar e apanhar ---

## Caixas (RigidBody3D) batidas andando ganham velocidade na direção do empurrão.
func _push_bodies(wanted: Vector3) -> void:
	for i in get_slide_collision_count():
		var c := get_slide_collision(i)
		var rb := c.get_collider() as RigidBody3D
		if rb == null:
			continue
		var dir := -c.get_normal()
		dir.y = 0.0
		if dir.length() < 0.3:
			continue  # em cima da caixa
		dir = dir.normalized()
		var goal := maxf(wanted.dot(dir), 0.0) * minf(push_mass / rb.mass, 1.0)
		var now := rb.linear_velocity.dot(dir)
		if goal > now:
			rb.apply_central_impulse(dir * (goal - now) * rb.mass * push_strength)


func _on_hurt(_amount: int, hit: Hitbox) -> void:
	_knock = hit.push_direction(global_position) * hit.knockback
	velocity.y = maxf(velocity.y, 3.0)
	if camera_rig:
		camera_rig.shake(hurt_shake)


# --- Degraus ---

## Bateu numa parede baixa? Sobe, avança e desce até o topo do degrau.
func _try_step_up(motion: Vector3) -> bool:
	if motion.length() < 0.001:
		return false
	var from := global_transform
	var hit := KinematicCollision3D.new()
	if not test_move(from, motion, hit):
		return false  # caminho livre
	if hit.get_normal().angle_to(Vector3.UP) <= floor_max_angle:
		return false  # é rampa: o move_and_slide resolve
	var up := Vector3.UP * step_height
	if test_move(from, up, hit):
		up = hit.get_travel()  # teto baixo
	if up.y < 0.05:
		return false
	var forward := motion.normalized() * maxf(motion.length(), step_min_forward)
	var raised := from.translated(up)
	if test_move(raised, forward):
		return false  # alto demais
	var ahead := raised.translated(forward)
	if not test_move(ahead, -up, hit):
		return false  # sem chão do outro lado
	if hit.get_normal().angle_to(Vector3.UP) > floor_max_angle:
		return false
	global_position = ahead.origin + hit.get_travel()
	return true


# --- Visual ---

func _update_visuals(delta: float) -> void:
	var t := 1.0 - exp(-turn_speed * delta)
	if camera_rig and camera_rig.is_first_person():
		model.rotation.y = camera_rig.get_yaw()  # corpo olha para onde a câmera olha
	elif _move_dir.length() > 0.1:
		model.rotation.y = lerp_angle(model.rotation.y, atan2(-_move_dir.x, -_move_dir.z), t)
	var height := crouch_height if _crouched else stand_height
	model.scale.y = lerpf(model.scale.y, height / stand_height, 1.0 - exp(-15.0 * delta))
	if camera_target:
		var eye := crouch_eye if _crouched else stand_eye
		camera_target.position.y = lerpf(camera_target.position.y, eye, 1.0 - exp(-15.0 * delta))


# --- Save (a fase chama; o objeto só diz o que guardar) ---

func save_state() -> Dictionary:
	var d := {"pos": global_position, "yaw": model.rotation.y}
	if health:
		d["hp"] = health.current
	if camera_rig:
		d["view_yaw"] = camera_rig.yaw_node.rotation.y
		d["first_person"] = camera_rig.is_first_person()
	return d


func load_state(d: Dictionary) -> void:
	global_position = d.get("pos", global_position)
	velocity = Vector3.ZERO
	model.rotation.y = d.get("yaw", model.rotation.y)
	if health and d.has("hp"):
		health.set_current(d.hp)
	if camera_rig:
		camera_rig.yaw_node.rotation.y = d.get("view_yaw", camera_rig.yaw_node.rotation.y)
		if d.get("first_person", false) != camera_rig.is_first_person():
			camera_rig.set_first_person(d.first_person, true)
