class_name Interactor
extends Node
## Raio saindo do centro da câmera. Interage (E), pega/solta objetos
## do grupo `carry_group` e arremessa (ataque) o que estiver carregando.

signal target_changed(prompt: String)  ## "" = nada na mira
signal picked(body: RigidBody3D)
signal dropped(body: RigidBody3D)
signal thrown(body: RigidBody3D)

@export var camera: Camera3D
@export var body: CollisionObject3D  ## quem interage (o raio ignora)
@export var reach_origin: Node3D  ## alcance medido daqui (ex.: olhos)
@export var reach := 2.5
@export var ray_length := 12.0  ## longo o bastante para a câmera em 3ª pessoa
@export_flags_3d_physics var ray_mask := 1 | 8 | 64  ## mundo, objetos, interação

@export_group("Carregar")
@export var carry_group := &"carregavel"
@export var max_carry_mass := 10.0
@export var hold_distance := 1.6
@export var hold_strength := 14.0  ## quão rápido o objeto vai para a frente
@export var break_distance := 2.5  ## solta se ficar preso longe
@export var throw_speed := 11.0

var _held: RigidBody3D
var _target: Object
var _prompt := ""


func _physics_process(_delta: float) -> void:
	if _held and not is_instance_valid(_held):
		_held = null
	if _held:
		_update_hold()
		_set_prompt("Soltar [E]  ·  Arremessar [clique]")
		return
	_target = _find_target()
	if _target is Interactable:
		_set_prompt((_target as Interactable).prompt + " [E]")
	elif _target is RigidBody3D:
		_set_prompt("Pegar [E]")
	else:
		_set_prompt("")


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("interact"):
		if _held:
			drop()
		elif _target is Interactable:
			(_target as Interactable).interact(body)
		elif _target is RigidBody3D:
			pick(_target as RigidBody3D)
	elif event.is_action_pressed("attack") and _held:
		throw()
		get_viewport().set_input_as_handled()  # não ataca junto


func is_holding() -> bool:
	return _held != null


func pick(rb: RigidBody3D) -> void:
	_held = rb
	if body is PhysicsBody3D:
		rb.add_collision_exception_with(body)  # não empurra quem carrega
	picked.emit(rb)


func drop() -> void:
	if _held == null:
		return
	var rb := _held
	_held = null
	if body is PhysicsBody3D:
		rb.remove_collision_exception_with(body)
	dropped.emit(rb)


func throw() -> void:
	if _held == null:
		return
	var rb := _held
	drop()
	rb.linear_velocity = _forward() * throw_speed
	thrown.emit(rb)


func _find_target() -> Object:
	if camera == null:
		return null
	var from := camera.global_position
	var q := PhysicsRayQueryParameters3D.create(from, from + _forward() * ray_length, ray_mask)
	q.collide_with_areas = true
	if body:
		q.exclude = [body.get_rid()]
	var hit := camera.get_world_3d().direct_space_state.intersect_ray(q)
	if hit.is_empty():
		return null
	var origin := reach_origin.global_position if reach_origin else from
	if origin.distance_to(hit.position) > reach:
		return null
	var col: Object = hit.collider
	if col is Interactable and (col as Interactable).enabled:
		return col
	if col is RigidBody3D and (col as RigidBody3D).is_in_group(carry_group) \
			and (col as RigidBody3D).mass <= max_carry_mass:
		return col
	return null


func _update_hold() -> void:
	var origin := reach_origin.global_position if reach_origin else camera.global_position
	var target := origin + _forward() * hold_distance
	var diff := target - _held.global_position
	if diff.length() > break_distance:
		drop()
		return
	_held.linear_velocity = diff * hold_strength
	_held.angular_velocity *= 0.8


func _forward() -> Vector3:
	return -camera.global_basis.z


func _set_prompt(text: String) -> void:
	if text != _prompt:
		_prompt = text
		target_changed.emit(text)
