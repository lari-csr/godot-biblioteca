class_name Keypad
extends Room
## Cadeado com senha numérica (um close). Clique em cima ou embaixo de cada
## número para mudar; "Abrir" confere. Acertou: roda open_action.

@export var code: String = "0000"
## O que acontece ao acertar (ex.: liga "porta_destrancada" e fecha o close).
@export var open_action: ActionData
@export var wrong_text: String = "Não abriu. A senha está errada."
@export var center: Vector2 = Vector2(320, 150)
@export var body_color: Color = Color(0.78, 0.62, 0.25)

var digits: PackedInt32Array = PackedInt32Array()
var _shake: float = 0.0
var _open: bool = false

const WHEEL := Vector2(26, 34)
const GAP := 8.0


func _ready() -> void:
	closeup = true
	digits.resize(code.length())
	digits.fill(0)


## Retângulo da rodinha i.
func wheel_rect(i: int) -> Rect2:
	var total := code.length() * WHEEL.x + (code.length() - 1) * GAP
	var x := center.x - total / 2.0 + i * (WHEEL.x + GAP)
	return Rect2(Vector2(x, center.y - WHEEL.y / 2.0), WHEEL)


func open_rect() -> Rect2:
	return Rect2(center + Vector2(-34, 44), Vector2(68, 20))


func handle_click(p: Vector2, right: bool) -> bool:
	if right or _open:
		return false
	for i in code.length():
		var r := wheel_rect(i)
		# Metade de cima soma, metade de baixo diminui (área um pouco maior que a rodinha).
		if r.grow_individual(0, 18, 0, 0).has_point(p) and p.y < r.get_center().y:
			digits[i] = (digits[i] + 1) % 10
			queue_redraw()
			return true
		if r.grow_individual(0, 0, 0, 18).has_point(p):
			digits[i] = (digits[i] + 9) % 10
			queue_redraw()
			return true
	if open_rect().has_point(p):
		try_open()
		return true
	return false


func entered() -> String:
	var s := ""
	for d in digits:
		s += str(d)
	return s


func try_open() -> bool:
	if entered() == code:
		_open = true
		queue_redraw()
		if open_action:
			action_requested.emit(open_action, center)
		return true
	_shake = 1.0
	var a := ActionData.new()
	a.text = wrong_text
	action_requested.emit(a, center)
	return false


func _process(delta: float) -> void:
	if _shake > 0.0:
		_shake = maxf(0.0, _shake - delta * 3.0)
		queue_redraw()


func _draw() -> void:
	var off := Vector2(sin(_shake * 40.0) * 6.0 * _shake, 0)
	draw_set_transform(off)
	var w := code.length() * (WHEEL.x + GAP) + 40.0
	# Alça.
	var lift := -14.0 if _open else 0.0
	draw_arc(center + Vector2(0, -50 + lift), 34.0, PI, TAU, 24, Color(0.55, 0.55, 0.6), 10.0)
	draw_line(center + Vector2(-34, -50 + lift), center + Vector2(-34, -30), Color(0.55, 0.55, 0.6), 10.0)
	draw_line(center + Vector2(34, -50 + lift), center + Vector2(34, -30 + lift), Color(0.55, 0.55, 0.6), 10.0)
	# Corpo.
	var body := Rect2(center + Vector2(-w / 2.0, -38), Vector2(w, 110))
	draw_rect(body.grow(2), body_color.darkened(0.5))
	draw_rect(body, body_color)
	draw_rect(Rect2(body.position, Vector2(body.size.x, 6)), body_color.lightened(0.3))
	var font := ThemeDB.fallback_font
	for i in code.length():
		var r := wheel_rect(i)
		draw_rect(r.grow(2), Color(0.1, 0.08, 0.05))
		draw_rect(r, Color(0.95, 0.93, 0.88))
		var s := str(digits[i])
		var sw := font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, 20).x
		draw_string(font, Vector2(r.get_center().x - sw / 2.0, r.end.y - 9), s, HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color(0.15, 0.1, 0.05))
		# Setinhas.
		var c := r.get_center()
		draw_colored_polygon(PackedVector2Array([c + Vector2(-6, -24), c + Vector2(6, -24), c + Vector2(0, -31)]), Color(1, 0.95, 0.8))
		draw_colored_polygon(PackedVector2Array([c + Vector2(-6, 24), c + Vector2(6, 24), c + Vector2(0, 31)]), Color(1, 0.95, 0.8))
	var ob := open_rect()
	draw_rect(ob, Color(0.25, 0.5, 0.3) if not _open else Color(0.3, 0.8, 0.4))
	var t := "Abrir" if not _open else "Aberto!"
	var tw := font.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, 10).x
	draw_string(font, Vector2(ob.get_center().x - tw / 2.0, ob.end.y - 6), t, HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color.WHITE)
	draw_set_transform(Vector2.ZERO)
