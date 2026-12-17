class_name CameraRig
extends Node3D
## Câmera que orbita um alvo. Usa SpringArm3D para não atravessar paredes.
## Troca entre terceira e primeira pessoa (ação "toggle_view").
## Extras: tremor (shake) e balanço da cabeça na 1ª pessoa (ação "toggle_bob").

signal view_changed(first_person: bool)

@export var target: Node3D  ## ponto seguido (ex.: cabeça do personagem)
@export var yaw_node: Node3D
@export var pitch_node: Node3D
@export var spring_arm: SpringArm3D
@export var camera: Camera3D

@export_group("Controle")
@export var mouse_sensitivity := 0.0025  ## radianos por pixel
@export var stick_speed := 3.0  ## radianos por segundo no analógico
@export var invert_y := false
## false: na 3ª pessoa, segure o botão direito para girar (mouse fica livre).
@export var capture_in_third_person := false

@export_group("Terceira pessoa")
@export var distance := 4.0
@export_range(-89.0, 89.0) var pitch_min_deg := -60.0
@export_range(-89.0, 89.0) var pitch_max_deg := 35.0
@export var follow_speed := 14.0  ## suaviza o eixo Y (degraus, agachar)
@export var hide_body_distance := 0.7  ## esconde o corpo se a câmera chegar perto

@export_group("Primeira pessoa")
@export var start_first_person := false
@export_range(-89.0, 89.0) var fp_pitch_min_deg := -85.0
@export_range(-89.0, 89.0) var fp_pitch_max_deg := 85.0
@export var switch_time := 0.25
@export_flags_3d_render var body_layer := 2  ## camada visual do corpo do personagem

@export_group("Tremor")
@export var shake_max_offset := 0.25  ## metros
@export var shake_max_roll_deg := 4.0
@export var shake_decay := 1.6  ## quanto do tremor some por segundo
@export var shake_speed := 25.0

@export_group("Balanço da cabeça (1ª pessoa)")
@export var head_bob := true
@export var bob_frequency := 2.2  ## passos por segundo andando
@export var bob_height := 0.05
@export var bob_side := 0.03

var _first_person := false
var _tween: Tween
var _trauma := 0.0
var _noise := FastNoiseLite.new()
var _time := 0.0
var _bob_phase := 0.0
var _bob_weight := 0.0
var _last_target := Vector3.ZERO
var _target_speed := 0.0


func _ready() -> void:
	top_level = true
	process_physics_priority = 10  # roda depois do personagem
	if target:
		global_position = target.global_position
	spring_arm.spring_length = distance
	if start_first_person:
		set_first_person(true, true)
	elif capture_in_third_person:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("toggle_view"):
		set_first_person(not _first_person)
	elif event.is_action_pressed("toggle_bob"):
		head_bob = not head_bob
	elif event.is_action_pressed("release_mouse"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	elif event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_RIGHT and not _wants_capture():
			# 3ª pessoa: prende o mouse só enquanto segura
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED if mb.pressed else Input.MOUSE_MODE_VISIBLE
		elif mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT and _wants_capture() \
				and Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
			get_viewport().set_input_as_handled()  # esse clique só prende o mouse
	elif event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		rotate_view((event as InputEventMouseMotion).screen_relative * mouse_sensitivity)


func _process(delta: float) -> void:
	var look := Input.get_vector("look_left", "look_right", "look_up", "look_down")
	if look != Vector2.ZERO:
		rotate_view(look * stick_speed * delta)
	# câmera colada no corpo (1ª pessoa ou parede atrás): esconde o corpo
	camera.set_cull_mask_value(_layer_index(), spring_arm.get_hit_length() >= hide_body_distance)
	_update_offsets(delta)


## Faz a câmera tremer. amount 0..1 (soma com o tremor atual).
func shake(amount: float) -> void:
	_trauma = clampf(_trauma + amount, 0.0, 1.0)


func get_trauma() -> float:
	return _trauma


func _update_offsets(delta: float) -> void:
	_time += delta
	_trauma = maxf(_trauma - shake_decay * delta, 0.0)
	var k := _trauma * _trauma  # quadrado: tremor fraco some rápido
	var t := _time * shake_speed
	var off := Vector2(_noise.get_noise_2d(t, 0.0), _noise.get_noise_2d(0.0, t)) * shake_max_offset * k
	camera.rotation.z = deg_to_rad(shake_max_roll_deg) * k * _noise.get_noise_2d(t, t)
	# balanço: só na 1ª pessoa, andando no chão
	var walking := _first_person and head_bob and _target_speed > 0.5
	_bob_weight = move_toward(_bob_weight, 1.0 if walking else 0.0, delta * 4.0)
	if walking:
		_bob_phase += delta * bob_frequency * TAU * clampf(_target_speed / 4.5, 0.5, 1.8)
	off.y += sin(_bob_phase * 2.0) * bob_height * _bob_weight  # 2 batidas por ciclo
	off.x += sin(_bob_phase) * bob_side * _bob_weight
	camera.h_offset = off.x
	camera.v_offset = off.y


func _physics_process(delta: float) -> void:
	if target == null:
		return
	var p := target.global_position
	# velocidade do alvo (para o balanço), sem depender do script do personagem
	var flat := Vector2(p.x - _last_target.x, p.z - _last_target.z).length() / maxf(delta, 0.0001)
	_target_speed = lerpf(_target_speed, flat if flat < 30.0 else 0.0, 0.3)
	_last_target = p
	global_position.x = p.x
	global_position.z = p.z
	global_position.y = lerpf(global_position.y, p.y, 1.0 - exp(-follow_speed * delta))


## Gira a câmera. x = horizontal, y = vertical (positivo olha para baixo).
func rotate_view(amount: Vector2) -> void:
	yaw_node.rotation.y -= amount.x
	var dy := -amount.y if invert_y else amount.y
	pitch_node.rotation.x = _clamp_pitch(pitch_node.rotation.x - dy)


func set_first_person(on: bool, instant := false) -> void:
	_first_person = on
	var length := 0.0 if on else distance
	if _tween:
		_tween.kill()
	if instant:
		spring_arm.spring_length = length
	else:
		_tween = create_tween().set_trans(Tween.TRANS_SINE)
		_tween.tween_property(spring_arm, "spring_length", length, switch_time)
	if _wants_capture():
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	else:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	pitch_node.rotation.x = _clamp_pitch(pitch_node.rotation.x)
	view_changed.emit(on)


func is_first_person() -> bool:
	return _first_person


## Ângulo horizontal da câmera, usado para andar relativo à câmera.
func get_yaw() -> float:
	return yaw_node.rotation.y


func _wants_capture() -> bool:
	return _first_person or capture_in_third_person


func _clamp_pitch(value: float) -> float:
	var lo := fp_pitch_min_deg if _first_person else pitch_min_deg
	var hi := fp_pitch_max_deg if _first_person else pitch_max_deg
	return clampf(value, deg_to_rad(lo), deg_to_rad(hi))


func _layer_index() -> int:
	# converte a máscara (ex.: 2) no número da camada (ex.: 2)
	for i in 20:
		if body_layer & (1 << i):
			return i + 1
	return 2
