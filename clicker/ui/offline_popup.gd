class_name OfflinePopup
extends Control
## Tela "Enquanto você estava fora". Use show_gain(segundos, ganho, nome da moeda).

signal closed

var _text: RichTextLabel


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	visible = false
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.6)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(dim)
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	var panel := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.1, 0.11, 0.18)
	sb.border_color = Color(0.55, 0.85, 1.0)
	sb.set_border_width_all(3)
	sb.set_corner_radius_all(14)
	sb.set_content_margin_all(28)
	panel.add_theme_stylebox_override("panel", sb)
	center.add_child(panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 18)
	panel.add_child(box)
	var title := Label.new()
	title.text = "Enquanto você estava fora..."
	title.add_theme_font_size_override("font_size", 28)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(title)
	_text = RichTextLabel.new()
	_text.bbcode_enabled = true
	_text.fit_content = true
	_text.scroll_active = false
	_text.custom_minimum_size = Vector2(460, 0)
	box.add_child(_text)
	var ok := Button.new()
	ok.text = "Coletar"
	ok.custom_minimum_size = Vector2(0, 44)
	ok.pressed.connect(close)
	box.add_child(ok)


func show_gain(seconds: float, gain: Big, currency: String, capped_hours: float, efficiency: float) -> void:
	var capped := seconds > capped_hours * 3600.0
	_text.text = "[center]Você ficou fora por [b]%s[/b].\n\nSeus geradores juntaram\n[font_size=34][color=#7fd8ff]+%s[/color][/font_size]\n%s\n\n[color=#8a8fa8][font_size=13]%s%% da produção normal%s[/font_size][/color][/center]" % [
		NumberFormat.time(seconds), NumberFormat.big(gain), currency,
		NumberFormat.small(efficiency * 100.0), " · limite de %sh atingido" % NumberFormat.small(capped_hours) if capped else ""]
	visible = true


func close() -> void:
	visible = false
	closed.emit()


func _unhandled_input(event: InputEvent) -> void:
	if visible and (event.is_action_pressed("ui_accept") or event.is_action_pressed("ui_cancel")):
		get_viewport().set_input_as_handled()
		close()
