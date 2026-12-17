class_name PressurePlate
extends Area3D
## Placa de pressão: ligada enquanto o jogador ou um objeto pesado estiver em cima.

signal changed(is_pressed: bool)

@export var plate: Node3D  ## parte visual que afunda
@export var min_mass := 2.0  ## RigidBody3D mais leve que isso não aperta
@export var press_depth := 0.06

var is_pressed := false
var _rest := 0.0


func _ready() -> void:
	_rest = plate.position.y
	body_entered.connect(func(_b: Node3D) -> void: _update())
	body_exited.connect(func(_b: Node3D) -> void: _update.call_deferred())


func _update() -> void:
	var now := false
	for b in get_overlapping_bodies():
		if b is CharacterBody3D or (b is RigidBody3D and (b as RigidBody3D).mass >= min_mass):
			now = true
	if now == is_pressed:
		return
	is_pressed = now
	plate.position.y = _rest - press_depth if now else _rest
	changed.emit(now)
