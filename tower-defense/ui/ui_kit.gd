class_name UiKit
## Atalhos para montar a interface em código (mesmas cores e estilos em tudo).

const BG := Color(0.1, 0.11, 0.16, 0.95)
const BORDER := Color(0.32, 0.36, 0.5)
const TEXT := Color(0.93, 0.94, 0.98)
const TEXT_DIM := Color(0.66, 0.69, 0.8)
const GOOD := Color(0.45, 0.95, 0.5)
const BAD := Color(1.0, 0.45, 0.4)
const GOLD := Color(1.0, 0.84, 0.3)
const LIFE := Color(1.0, 0.4, 0.45)


static func panel_style(bg: Color = BG, border: Color = BORDER, radius: int = 8, margin: int = 10) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(radius)
	sb.set_content_margin_all(margin)
	return sb


static func panel(margin: int = 10) -> PanelContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", panel_style(BG, BORDER, 8, margin))
	return p


static func label(text: String, size: int = 15, color: Color = TEXT) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	return l


static func button(text: String, cb: Callable, size: int = 15) -> Button:
	var b := Button.new()
	b.text = text
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_size_override("font_size", size)
	var normal := panel_style(Color(0.18, 0.2, 0.28), BORDER, 6, 6)
	var hover := panel_style(Color(0.24, 0.27, 0.38), Color(0.5, 0.56, 0.75), 6, 6)
	var pressed := panel_style(Color(0.3, 0.34, 0.5), GOLD, 6, 6)
	var disabled := panel_style(Color(0.13, 0.14, 0.19), Color(0.22, 0.24, 0.32), 6, 6)
	b.add_theme_stylebox_override("normal", normal)
	b.add_theme_stylebox_override("hover", hover)
	b.add_theme_stylebox_override("pressed", pressed)
	b.add_theme_stylebox_override("hover_pressed", pressed)
	b.add_theme_stylebox_override("disabled", disabled)
	b.add_theme_color_override("font_disabled_color", Color(0.45, 0.47, 0.55))
	b.pressed.connect(cb)
	return b


static func hex(c: Color) -> String:
	return c.to_html(false)
