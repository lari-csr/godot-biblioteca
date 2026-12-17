class_name ScreenShake
extends Node
## Treme a câmera. shake(força) soma tremor; ele some sozinho.

@export var camera: Camera2D
## Deslocamento máximo em pixels.
@export var max_offset: float = 14.0
## Quanto o tremor cai por segundo.
@export var decay: float = 2.5

var _trauma := 0.0


## amount de 0 a 1.
func shake(amount: float) -> void:
	_trauma = minf(1.0, _trauma + amount)


func _process(delta: float) -> void:
	if _trauma <= 0.0:
		return
	_trauma = maxf(0.0, _trauma - decay * delta)
	var k := _trauma * _trauma
	camera.offset = Vector2(randf_range(-1, 1), randf_range(-1, 1)) * max_offset * k
