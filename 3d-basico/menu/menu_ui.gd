class_name MenuUI
extends RefCounted
## Peças de interface usadas pelos dois menus (só funções estáticas).


## Caixa centralizada com título; devolve a VBox onde entram os botões.
static func panel(parent: Node, title: String) -> VBoxContainer:
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	parent.add_child(center)
	var box := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.08, 0.09, 0.13, 0.92)
	sb.set_corner_radius_all(10)
	sb.set_content_margin_all(28)
	box.add_theme_stylebox_override("panel", sb)
	center.add_child(box)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 12)
	box.add_child(v)
	var t := Label.new()
	t.text = title
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	t.add_theme_font_size_override("font_size", 40)
	t.add_theme_color_override("font_color", Color(1, 0.85, 0.3))
	v.add_child(t)
	return v


## Botão grande; `on_press` é chamado ao clicar (mouse, Enter ou A do controle).
static func button(parent: Node, text: String, on_press: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(280, 48)
	b.add_theme_font_size_override("font_size", 24)
	b.pressed.connect(on_press)
	parent.add_child(b)
	return b


## Texto pequeno (avisos e controles).
static func note(parent: Node, text: String) -> Label:
	var l := Label.new()
	l.text = text
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", 16)
	l.modulate = Color(1, 1, 1, 0.75)
	parent.add_child(l)
	return l
