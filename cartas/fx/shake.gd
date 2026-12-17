class_name Shake
extends Node
## Tremor: sacode o nó target (um Node2D) e volta para o lugar.

@export var target: Node2D
@export var decay: float = 4.0
@export var max_offset: float = 14.0

var _amount: float = 0.0
var _origin: Vector2


func _ready() -> void:
	if target:
		_origin = target.position


## strength de 0 a 1.
func shake(strength: float = 0.6) -> void:
	if target and _amount <= 0.0:
		_origin = target.position
	_amount = clampf(maxf(_amount, strength), 0.0, 1.0)


func _process(delta: float) -> void:
	if not target or _amount <= 0.0:
		return
	_amount = maxf(0.0, _amount - decay * delta)
	var a := _amount * _amount * max_offset
	target.position = _origin + Vector2(randf_range(-a, a), randf_range(-a, a))
