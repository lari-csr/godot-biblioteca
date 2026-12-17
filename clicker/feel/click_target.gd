@tool
class_name ClickTarget
extends Control
## Objeto principal clicável (um cristal desenhado). Afunda ao clicar e solta ondas.
## Avisa com `pressed_at(posição global)`. Teclado: chame press().

signal pressed_at(global_pos: Vector2)

@export var radius: float = 120.0:
	set(v):
		radius = v
		queue_redraw()
@export var color: Color = Color(0.35, 0.8, 1.0):
	set(v):
		color = v
		queue_redraw()
## Quanto encolhe ao apertar (0,88 = 88%).
@export var press_scale: float = 0.88
@export var idle_motion: bool = true

var _t: float = 0.0
var _hover: bool = false
var _rings: Array[Vector2] = []  ## x = idade, y = força
var _tween: Tween


func _ready() -> void:
	custom_minimum_size = Vector2(radius, radius) * 2.3
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	mouse_entered.connect(func() -> void: _hover = true)
	mouse_exited.connect(func() -> void: _hover = false)


func _process(delta: float) -> void:
	_t += delta
	pivot_offset = size / 2.0
	if idle_motion and not Engine.is_editor_hint():
		rotation = sin(_t * 0.8) * 0.04
	for i in range(_rings.size() - 1, -1, -1):
		_rings[i].x += delta
		if _rings[i].x > 0.5:
			_rings.remove_at(i)
	queue_redraw()


func _has_point(point: Vector2) -> bool:
	return point.distance_to(size / 2.0) <= radius


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		accept_event()
		press(get_global_mouse_position())


## Aperta o objeto (animação + sinal). Sem posição: usa o centro.
func press(global_pos: Vector2 = Vector2.INF) -> void:
	if global_pos == Vector2.INF:
		global_pos = global_position + size / 2.0
	if _tween:
		_tween.kill()
	scale = Vector2(press_scale, press_scale * 0.96)
	_tween = create_tween()
	_tween.tween_property(self, "scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
	_rings.append(Vector2(0.0, 1.0))
	pressed_at.emit(global_pos)


func _draw() -> void:
	var c := size / 2.0
	var r := radius * (1.0 + (sin(_t * 2.0) * 0.015 if idle_motion else 0.0))
	# brilho atrás
	var glow := 0.18 + (0.1 if _hover else 0.0)
	for i in 4:
		draw_circle(c, r * (1.25 - i * 0.07), Color(color, glow * 0.25))
	# ondas do clique
	for ring in _rings:
		var k := ring.x / 0.5
		draw_arc(c, r * (0.9 + k * 0.5), 0, TAU, 48, Color(color.lightened(0.5), 1.0 - k), 4.0 * (1.0 - k))
	# cristal: hexágono alongado com facetas
	var top := c + Vector2(0, -r)
	var bot := c + Vector2(0, r)
	var lu := c + Vector2(-r * 0.72, -r * 0.35)
	var ru := c + Vector2(r * 0.72, -r * 0.35)
	var ld := c + Vector2(-r * 0.72, r * 0.35)
	var rd := c + Vector2(r * 0.72, r * 0.35)
	var mid := c + Vector2(0, -r * 0.1)
	var dark := color.darkened(0.45)
	var light := color.lightened(0.35)
	draw_colored_polygon(PackedVector2Array([top, ru, mid, lu]), light)
	draw_colored_polygon(PackedVector2Array([lu, mid, bot, ld]), color)
	draw_colored_polygon(PackedVector2Array([ru, rd, bot, mid]), dark)
	var outline := PackedVector2Array([top, ru, rd, bot, ld, lu, top])
	draw_polyline(outline, color.lightened(0.7), 3.0, true)
	draw_line(mid, top, Color(1, 1, 1, 0.35), 2.0)
	draw_line(mid, bot, Color(1, 1, 1, 0.2), 2.0)
	draw_line(lu, mid, Color(1, 1, 1, 0.25), 2.0)
	draw_line(ru, mid, Color(1, 1, 1, 0.15), 2.0)
	# reflexo que passa
	var shine := fmod(_t * 0.35, 1.0)
	if shine < 0.3:
		var y := lerpf(-r, r, shine / 0.3)
		var w := r * 0.72 * (1.0 - absf(y) / r * 0.5)
		draw_line(c + Vector2(-w * 0.6, y + 10), c + Vector2(w * 0.6, y - 10), Color(1, 1, 1, 0.25), 6.0)
