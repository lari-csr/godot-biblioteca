@tool
class_name StatusZone
extends Area2D
## Chão que aplica um efeito em quem pisa (poça de veneno, fogo, gelo, lama).
## Quem pisa precisa de apply_status(effect). Máscara: jogador, inimigo, aliado.

@export var effect: StatusEffectData:
	set(value):
		effect = value
		queue_redraw()
@export var size_tiles: Vector2i = Vector2i(3, 2):
	set(value):
		size_tiles = value
		_refresh()
@export var tile_size: int = 16
## Reaplica a cada X segundos enquanto a pessoa está em cima.
@export var interval: float = 0.25

var _t: float = 0.0


func _ready() -> void:
	z_index = 0
	_refresh()


func _refresh() -> void:
	var shape_node := get_node_or_null("Shape") as CollisionShape2D
	if not shape_node:
		shape_node = CollisionShape2D.new()
		shape_node.name = "Shape"
		add_child(shape_node)
	var r := RectangleShape2D.new()
	r.size = Vector2(size_tiles * tile_size) - Vector2(6, 6)
	shape_node.shape = r
	queue_redraw()


func _physics_process(delta: float) -> void:
	if Engine.is_editor_hint() or not effect:
		return
	_t -= delta
	if _t > 0.0:
		return
	_t = interval
	for b in get_overlapping_bodies():
		if b.has_method("apply_status"):
			b.apply_status(effect)


func _process(_delta: float) -> void:
	if not Engine.is_editor_hint():
		queue_redraw()


func _draw() -> void:
	if not effect:
		return
	var size := Vector2(size_tiles * tile_size)
	var r := Rect2(-size / 2.0, size)
	var c := effect.color
	var t := Time.get_ticks_msec() / 1000.0
	draw_rect(r.grow(-1), Color(c.r, c.g, c.b, 0.35))
	draw_rect(r.grow(-1), Color(c.r, c.g, c.b, 0.7), false, 1.0)
	# bolhas / faíscas que mexem
	var rng := RandomNumberGenerator.new()
	rng.seed = 3
	for i in int(size.x * size.y / 90.0):
		var p := Vector2(rng.randf_range(r.position.x + 3, r.end.x - 3), rng.randf_range(r.position.y + 3, r.end.y - 3))
		var k := fmod(t * 0.8 + rng.randf(), 1.0)
		if effect.id == &"burn":
			draw_rect(Rect2(p + Vector2(0, -k * 6), Vector2(1.5, 2)), Color(1, 0.8 - k * 0.5, 0.2, 1.0 - k))
		elif effect.id == &"freeze":
			draw_rect(Rect2(p, Vector2(1, 1)), Color(1, 1, 1, 0.5 + 0.5 * sin(t * 3 + i)))
		else:
			draw_circle(p, 1.0 + k, Color(c.lightened(0.3), 1.0 - k))
