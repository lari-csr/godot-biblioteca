class_name DialogueBox
extends DialogueView
## Caixa de texto embaixo da tela: retrato, nome, texto, indicador de "próxima",
## escolhas e botões (automático, pular, histórico).

@export var show_portrait: bool = true
@export var box_color: Color = Color(0.08, 0.08, 0.13, 0.94)

var portrait: Portrait
var _name: Label
var _next: Label
var _auto_button: Button
var _panel: Panel
var _time: float = 0.0


func _build() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_panel = Panel.new()
	_panel.position = Vector2(40, 498)
	_panel.size = Vector2(1200, 202)
	_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sb := StyleBoxFlat.new()
	sb.bg_color = box_color
	sb.border_color = Color(0.9, 0.8, 0.55, 0.8)
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(10)
	_panel.add_theme_stylebox_override("panel", sb)
	add_child(_panel)
	portrait = Portrait.new()
	portrait.position = Vector2(18, 20)
	portrait.size = Vector2(160, 160)
	_panel.add_child(portrait)
	_name = Label.new()
	_name.position = Vector2(200, 12)
	_name.add_theme_font_size_override("font_size", 24)
	_panel.add_child(_name)
	label = _make_label()
	label.position = Vector2(200, 48)
	label.size = Vector2(970, 140)
	_panel.add_child(label)
	_next = Label.new()
	_next.text = "▼"
	_next.position = Vector2(1165, 170)
	_next.add_theme_font_size_override("font_size", 18)
	_panel.add_child(_next)
	var row := HBoxContainer.new()
	row.position = Vector2(820, -36)
	row.size = Vector2(380, 30)
	row.alignment = BoxContainer.ALIGNMENT_END
	_panel.add_child(row)
	_auto_button = _small_button(row, "BTN_AUTO", toggle_auto)
	_auto_button.toggle_mode = true
	_small_button(row, "BTN_SKIP", skip)
	_small_button(row, "BTN_HISTORY", func() -> void: history_requested.emit())
	choices_box = VBoxContainer.new()
	choices_box.position = Vector2(340, 180)
	choices_box.size = Vector2(600, 280)
	choices_box.alignment = BoxContainer.ALIGNMENT_END
	choices_box.add_theme_constant_override("separation", 8)
	add_child(choices_box)
	timer_bar = _make_timer_bar()
	timer_bar.position = Vector2(340, 466)
	timer_bar.size = Vector2(600, 10)
	add_child(timer_bar)


func _small_button(parent: Node, key: String, cb: Callable) -> Button:
	var b := Button.new()
	b.text = key
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_size_override("font_size", 14)
	b.pressed.connect(cb)
	parent.add_child(b)
	return b


func _present_line(l: DialogueLine) -> void:
	_name.text = l.display_name
	_name.add_theme_color_override("font_color", l.name_color)
	portrait.visible = show_portrait and l.character != null
	portrait.character = l.character
	portrait.mood = l.mood
	var has_portrait := portrait.visible
	label.position.x = 200.0 if has_portrait else 30.0
	label.size.x = 970.0 if has_portrait else 1140.0
	_name.position.x = label.position.x


func _on_auto_changed() -> void:
	_auto_button.set_pressed_no_signal(auto_advance)


func _process(delta: float) -> void:
	super._process(delta)
	_time += delta
	if portrait:
		portrait.talking = label.is_typing()
	if _next:
		_next.visible = visible and not label.is_typing() and runner != null and not runner.waiting_choice
		_next.position.y = 170 + sin(_time * 6.0) * 3.0
