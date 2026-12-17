class_name UiKit
## Atalhos para montar a interface em código (cores e estilos iguais em tudo).

const BG := Color(0.09, 0.1, 0.15, 1.0)
const BORDER := Color(0.35, 0.4, 0.55)
const TEXT_DIM := Color(0.7, 0.73, 0.85)
const GOOD := Color(0.45, 0.95, 0.5)
const BAD := Color(1.0, 0.45, 0.4)
const GOLD := Color(1.0, 0.85, 0.35)


static func panel_style(bg: Color = BG, border: Color = BORDER, radius: int = 8, margin: int = 12) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(radius)
	sb.set_content_margin_all(margin)
	return sb


static func label(text: String, size: int = 15, color: Color = Color.WHITE) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	return l


static func rich(text: String = "", width: float = 0.0) -> RichTextLabel:
	var r := RichTextLabel.new()
	r.bbcode_enabled = true
	r.fit_content = true
	r.scroll_active = false
	r.text = text
	if width > 0.0:
		r.custom_minimum_size.x = width
	return r


static func button(text: String, cb: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.focus_mode = Control.FOCUS_NONE
	b.pressed.connect(cb)
	return b


static func hex(c: Color) -> String:
	return c.to_html(false)
