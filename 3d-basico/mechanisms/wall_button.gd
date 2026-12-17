class_name WallButton
extends Node3D
## Botão de apertar (E). Afunda e volta. Avisa pelo sinal `pressed`.

signal pressed

@export var interactable: Interactable
@export var cap: Node3D  ## parte que afunda (anda em +Z local)
@export var press_depth := 0.06
@export var cooldown := 0.6

var _rest: Vector3
var _ready_at := 0


func _ready() -> void:
	_rest = cap.position
	interactable.interacted.connect(func(_by: Node) -> void: press())


func press() -> void:
	if Time.get_ticks_msec() < _ready_at:
		return
	_ready_at = Time.get_ticks_msec() + int(cooldown * 1000.0)
	var t := create_tween()
	t.tween_property(cap, "position", _rest - cap.basis.z * press_depth, 0.08)
	t.tween_property(cap, "position", _rest, 0.25)
	pressed.emit()
