class_name Puff
extends Node2D
## Efeito simples: pedaços que se espalham e somem (morte, vaso quebrando).

var color: Color = Color.WHITE
var pieces: int = 6
var spread: float = 14.0
var _dirs: Array[Vector2] = []
var _t: float = 0.0
const LIFE := 0.35


static func spawn(parent: Node, at: Vector2, col: Color, count: int = 6, dist: float = 14.0) -> void:
	var p := Puff.new()
	p.color = col
	p.pieces = count
	p.spread = dist
	p.position = at
	parent.add_child.call_deferred(p)


func _ready() -> void:
	z_index = 5
	for i in pieces:
		_dirs.append(Vector2.RIGHT.rotated(TAU * i / pieces + randf_range(-0.3, 0.3)) * randf_range(0.6, 1.0))


func _process(delta: float) -> void:
	_t += delta
	if _t >= LIFE:
		queue_free()
	queue_redraw()


func _draw() -> void:
	var k := _t / LIFE
	var ease_k := 1.0 - pow(1.0 - k, 3.0)
	var c := Color(color, 1.0 - k)
	for d in _dirs:
		var p := d * spread * ease_k + Vector2(0, -4)
		draw_rect(Rect2(p - Vector2(1.5, 1.5), Vector2(3, 3) * (1.0 - k * 0.5)), c)
