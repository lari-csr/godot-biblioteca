class_name NoiseEvent
extends Node2D
## Barulho: avisa quem está no grupo "noise_listeners" (método hear_noise)
## e desenha um anel que cresce até o raio (para o jogador ver até onde foi).

const GROUP := &"noise_listeners"

var radius: float = 80.0
var color: Color = Color(1, 1, 1)
var _t: float = 0.0


## Faz barulho em at. strength: quanto enche a suspeita (0 a 1).
static func make(parent: Node, at: Vector2, radius_px: float, strength: float = 0.5, show: bool = true) -> void:
	parent.get_tree().call_group(GROUP, "hear_noise", at, radius_px, strength)
	if show:
		var n := NoiseEvent.new()
		n.radius = radius_px
		n.position = at
		parent.add_child.call_deferred(n)


func _ready() -> void:
	z_index = -1
	var m := CanvasItemMaterial.new()
	m.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	material = m


func _process(delta: float) -> void:
	_t += delta / 0.45
	if _t >= 1.0:
		queue_free()
	queue_redraw()


func _draw() -> void:
	var k := 1.0 - pow(1.0 - _t, 2.0)
	draw_arc(Vector2.ZERO, radius * k, 0, TAU, 32, Color(color, 0.45 * (1.0 - _t)), 1.0)
