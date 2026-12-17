class_name BonusItem
extends Control
## A estrela clicável do bônus. Pisca, flutua e some no fim do tempo.

signal collected(item: BonusItem)
signal expired(item: BonusItem)

var kind: BonusKind
var lifetime: float = 12.0
var _age: float = 0.0
var _base_pos: Vector2
var _done: bool = false


func _ready() -> void:
	custom_minimum_size = Vector2(72, 72)
	size = custom_minimum_size
	pivot_offset = size / 2.0
	mouse_filter = Control.MOUSE_FILTER_STOP
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_base_pos = position
	scale = Vector2.ZERO
	create_tween().tween_property(self, "scale", Vector2.ONE, 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _process(delta: float) -> void:
	if _done:
		return
	_age += delta
	position = _base_pos + Vector2(sin(_age * 1.3) * 14.0, cos(_age * 1.9) * 9.0)
	rotation = sin(_age * 2.0) * 0.25
	var left := lifetime - _age
	modulate.a = clampf(left / 2.0, 0.0, 1.0) if left < 2.0 else 1.0
	if left < 3.0:
		visible = fmod(_age, 0.25) < 0.18 or left > 3.0
	if left <= 0.0:
		_done = true
		expired.emit(self)
		queue_free()
	queue_redraw()


func _gui_input(event: InputEvent) -> void:
	if _done:
		return
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		_done = true
		accept_event()
		collected.emit(self)
		var tw := create_tween().set_parallel()
		tw.tween_property(self, "scale", Vector2(1.8, 1.8), 0.25)
		tw.tween_property(self, "modulate:a", 0.0, 0.25)
		tw.chain().tween_callback(queue_free)


func _draw() -> void:
	var c := size / 2.0
	var col := kind.color if kind else Color.GOLD
	var pulse := 1.0 + sin(_age * 6.0) * 0.08
	draw_circle(c, 34.0 * pulse, Color(col, 0.25))
	var pts := PackedVector2Array()
	for i in 10:
		var r := (28.0 if i % 2 == 0 else 12.0) * pulse
		var a := -PI / 2.0 + i * TAU / 10.0
		pts.append(c + Vector2(cos(a), sin(a)) * r)
	draw_colored_polygon(pts, col)
	pts.append(pts[0])
	draw_polyline(pts, col.lightened(0.6), 2.0)
	draw_circle(c + Vector2(-5, -5), 4.0, Color(1, 1, 1, 0.7))
