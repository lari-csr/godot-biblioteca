class_name ScreenShake
extends Node
## Treme um nó (Control ou Node2D) mexendo a posição dele. shake(força em pixels).

@export var target: CanvasItem
## Quanto a força cai por segundo (maior = acaba mais rápido).
@export var decay: float = 5.0
@export var max_strength: float = 24.0

var strength: float = 0.0
var _base: Vector2
var _has_base: bool = false


func shake(amount: float) -> void:
	if target == null:
		return
	if not _has_base:
		_base = target.get("position")
		_has_base = true
	strength = minf(maxf(strength, amount), max_strength)


func _process(delta: float) -> void:
	if not _has_base or target == null:
		return
	if strength <= 0.1:
		strength = 0.0
		target.set("position", _base)
		_has_base = false
		return
	target.set("position", _base + Vector2(randf_range(-1, 1), randf_range(-1, 1)) * strength)
	strength = maxf(strength - strength * decay * delta - 1.0 * delta, 0.0)
