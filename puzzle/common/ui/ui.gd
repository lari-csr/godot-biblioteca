class_name UI
extends RefCounted
## Tema e peças de interface usados pelos menus e pela tela do puzzle.

const BG := Color(0.09, 0.09, 0.13)
const PANEL := Color(0.14, 0.14, 0.2)
const ACCENT := Color(1, 0.85, 0.4)
const TEXT := Color(0.92, 0.92, 0.96)
const DIM := Color(0.55, 0.55, 0.65)

static var _theme: Theme


static func theme() -> Theme:
	if _theme:
		return _theme
	var t := Theme.new()
	t.default_font_size = 10
	for state in ["normal", "hover", "pressed", "disabled", "focus"]:
		var sb := StyleBoxFlat.new()
		sb.set_corner_radius_all(4)
		sb.content_margin_left = 6
		sb.content_margin_right = 6
		sb.content_margin_top = 3
		sb.content_margin_bottom = 3
		match state:
			"normal":
				sb.bg_color = PANEL
				sb.border_color = Color(0.3, 0.3, 0.4)
				sb.set_border_width_all(1)
			"hover":
				sb.bg_color = PANEL.lightened(0.12)
				sb.border_color = Color(0.45, 0.45, 0.6)
				sb.set_border_width_all(1)
			"pressed":
				sb.bg_color = PANEL.darkened(0.2)
				sb.border_color = ACCENT
				sb.set_border_width_all(1)
			"disabled":
				sb.bg_color = PANEL.darkened(0.3)
			"focus":
				sb.draw_center = false
				sb.border_color = ACCENT
				sb.set_border_width_all(2)
		t.set_stylebox(state, "Button", sb)
	t.set_color("font_color", "Button", TEXT)
	t.set_color("font_hover_color", "Button", Color.WHITE)
	t.set_color("font_focus_color", "Button", Color.WHITE)
	t.set_color("font_disabled_color", "Button", DIM)
	t.set_color("font_color", "Label", TEXT)
	t.set_color("font_outline_color", "Label", Color.BLACK)
	t.set_constant("outline_size", "Label", 3)
	_theme = t
	return t


static func label(parent: Node, text: String, size: int = 10, color: Color = TEXT) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(l)
	return l


static func button(parent: Node, text: String, on_press: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.pressed.connect(func() -> void:
		Sfx.play("select")
		on_press.call())
	parent.add_child(b)
	return b


## Pontas de uma estrela de 5 pontas.
static func star_points(center: Vector2, outer: float, inner: float) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in 10:
		var r := outer if i % 2 == 0 else inner
		var a := -PI / 2.0 + PI * i / 5.0
		pts.append(center + Vector2(cos(a), sin(a)) * r)
	return pts


## Desenha n estrelas cheias de 3 (o resto apagado).
static func draw_stars(ci: CanvasItem, center: Vector2, filled: int, size: float = 6.0, gap: float = 15.0) -> void:
	for i in 3:
		var c := center + Vector2((i - 1) * gap, 0)
		ci.draw_colored_polygon(star_points(c, size + 1.5, size * 0.5 + 1.0), Color(0, 0, 0, 0.7))
		ci.draw_colored_polygon(star_points(c, size, size * 0.45), ACCENT if i < filled else Color(0.3, 0.3, 0.38))
