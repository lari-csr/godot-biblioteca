class_name UpgradeMenu
extends Control
## Mostra 3 melhorias sorteadas e espera escolher uma (mouse, teclas 1-3 ou
## controle). Pausa o jogo enquanto aberto. Emite chosen(upgrade).

signal chosen(upgrade: UpgradeData)

@export var upgrades: Array[UpgradeData] = []
@export var choices: int = 3

var _buttons: Array[Button] = []
var _options: Array[UpgradeData] = []
var _title: Label


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_preset(Control.PRESET_FULL_RECT)
	visible = false
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.6)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(dim)
	_title = Label.new()
	_title.text = "Escolha uma melhoria"
	_title.label_settings = _settings(16, Color(1, 0.95, 0.7))
	_title.position = Vector2(0, 80)
	_title.size = Vector2(640, 24)
	_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(_title)
	for i in choices:
		var b := Button.new()
		b.size = Vector2(150, 110)
		b.position = Vector2(320 - choices * 80 + i * 160 + 5, 120)
		b.add_theme_font_size_override("font_size", 10)
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		for state in ["normal", "hover", "pressed", "focus"]:
			b.add_theme_stylebox_override(state, _box(state))
		b.pressed.connect(_pick.bind(i))
		add_child(b)
		_buttons.append(b)


func _box(state: String) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.1, 0.1, 0.15) if state == "normal" else Color(0.16, 0.16, 0.24)
	sb.border_color = Color(1, 0.9, 0.5) if state == "focus" else Color(0.35, 0.35, 0.45)
	sb.set_border_width_all(3 if state == "focus" else 1)
	sb.set_corner_radius_all(4)
	if state == "focus":
		sb.draw_center = false  # o foco desenha só a borda por cima
	return sb


func _settings(size: int, color: Color) -> LabelSettings:
	var ls := LabelSettings.new()
	ls.font_size = size
	ls.font_color = color
	ls.outline_size = 4
	ls.outline_color = Color.BLACK
	return ls


func open() -> void:
	var pool := upgrades.duplicate()
	pool.shuffle()
	_options.clear()
	for i in choices:
		_options.append(pool[i % pool.size()])
	for i in choices:
		var up := _options[i]
		_buttons[i].text = "%d. %s\n\n%s" % [i + 1, up.title, up.description]
		_buttons[i].modulate = up.color.lerp(Color.WHITE, 0.6)
	visible = true
	get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_buttons[0].grab_focus()


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	var key := event as InputEventKey
	if key and key.pressed and not key.echo and key.keycode >= KEY_1 and key.keycode < KEY_1 + choices:
		get_viewport().set_input_as_handled()
		_pick(key.keycode - KEY_1)


func _pick(i: int) -> void:
	if not visible:
		return
	visible = false
	get_tree().paused = false
	Input.mouse_mode = Input.MOUSE_MODE_HIDDEN
	chosen.emit(_options[i])
