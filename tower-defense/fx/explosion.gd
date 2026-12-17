class_name Explosion
extends Node2D
## Círculo que cresce e some, com faíscas. Explosion.spawn(pai, posição, raio, cor).

@export var radius: float = 40.0
@export var color: Color = Color(1, 0.6, 0.2)
@export var duration: float = 0.35

var _t := 0.0
var _sparks: Array[Vector2] = []


static func spawn(parent: Node, at: Vector2, r: float, c: Color) -> Explosion:
	var e := Explosion.new()
	e.radius = r
	e.color = c
	e.position = at
	parent.add_child(e)
	return e


func _ready() -> void:
	z_index = 9
	for i in int(clampf(radius / 4.0, 4, 14)):
		_sparks.append(Vector2.from_angle(randf() * TAU) * randf_range(0.5, 1.2))


func _process(delta: float) -> void:
	_t += delta / duration
	if _t >= 1.0:
		queue_free()
		return
	queue_redraw()


func _draw() -> void:
	var k := 1.0 - pow(1.0 - _t, 3.0)   # começa rápido
	var a := 1.0 - _t
	draw_circle(Vector2.ZERO, radius * k, Color(color.r, color.g, color.b, 0.35 * a))
	draw_arc(Vector2.ZERO, radius * k, 0, TAU, 32, Color(color.r, color.g, color.b, a), 3.0)
	draw_circle(Vector2.ZERO, radius * 0.4 * (1.0 - _t), Color(1, 1, 0.8, a))
	for s in _sparks:
		draw_circle(s * radius * k, 2.5 * a + 0.5, Color(1, 0.9, 0.5, a))
