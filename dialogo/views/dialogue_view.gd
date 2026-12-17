class_name DialogueView
extends Control
## Base da caixa de texto e do balão: liga no DialogueRunner, digita a fala,
## mostra as escolhas (com tempo opcional), avança, automático e pular.
## Quem estende só monta o visual (_build, _present_line).

## Pediu para abrir o histórico (H ou botão).
signal history_requested
## A fala terminou de aparecer.
signal line_finished

@export var runner: DialogueRunner
## Avança sozinho depois de cada fala.
@export var auto_advance: bool = false
## Lê teclado, controle e clique. Desligue para controlar por código.
@export var input_enabled: bool = true
@export var font_size: int = 24

var label: TypewriterLabel
var voice: Voice
var choices_box: VBoxContainer
var timer_bar: ProgressBar
var line: DialogueLine

var _buttons: Array[Button] = []
var _time_left: float = 0.0
var _timeout: float = 0.0
var _auto_left: float = -1.0
var _focus: int = 0


func _ready() -> void:
	voice = Voice.new()
	add_child(voice)
	_build()
	label.character_typed.connect(voice.on_character)
	label.typing_finished.connect(_on_typing_finished)
	visible = false
	if runner:
		set_runner(runner)


func set_runner(r: DialogueRunner) -> void:
	runner = r
	r.line_started.connect(_on_line)
	r.choices_started.connect(_on_choices)
	r.ended.connect(_on_ended)


func is_open() -> bool:
	return visible


# --- Para estender ---

## Cria label, choices_box e timer_bar (e o resto do visual).
func _build() -> void:
	pass


## Nome, retrato, posição... (o texto quem mostra é a base).
func _present_line(_l: DialogueLine) -> void:
	pass


# --- Runner ---

func _on_line(l: DialogueLine) -> void:
	line = l
	visible = true
	_clear_choices()
	_present_line(l)
	voice.character = l.character
	label.speed_scale = Settings.text_speed
	label.show_text(l.text)
	_auto_left = -1.0


func _on_choices(options: Array[Dictionary], timeout: float) -> void:
	visible = true
	if label.is_typing():
		label.complete()
	_clear_choices()
	for o in options:
		var b := Button.new()
		b.text = "%d. %s" % [o.index + 1, TextParser.strip_tags(o.text)]
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.add_theme_font_size_override("font_size", font_size - 4)
		var i: int = o.index
		b.pressed.connect(func() -> void: _pick(i))
		b.mouse_entered.connect(func() -> void: _set_focus(i))
		choices_box.add_child(b)
		_buttons.append(b)
	choices_box.visible = true
	_timeout = timeout
	_time_left = timeout
	timer_bar.visible = timeout > 0.0
	_set_focus(0)


func _on_ended() -> void:
	_clear_choices()
	visible = false
	line = null


func _on_typing_finished() -> void:
	line_finished.emit()
	if auto_advance:
		_auto_left = Settings.auto_delay + label.get_parsed_text().length() * 0.015


# --- Ações ---

## Clique / Enter: completa o texto ou avança.
func press() -> void:
	if not runner or not runner.running or runner.waiting_choice:
		return
	if label.is_typing():
		label.complete()
	else:
		runner.advance()


func toggle_auto() -> void:
	auto_advance = not auto_advance
	if auto_advance and not label.is_typing() and runner and runner.running and not runner.waiting_choice:
		_auto_left = Settings.auto_delay
	_on_auto_changed()


func _on_auto_changed() -> void:
	pass


func skip() -> void:
	if runner and runner.running and not runner.waiting_choice:
		label.complete()
		runner.skip()


func _pick(i: int) -> void:
	if runner and runner.waiting_choice:
		_clear_choices()
		runner.choose(i)


func _set_focus(i: int) -> void:
	if _buttons.is_empty():
		return
	_focus = clampi(i, 0, _buttons.size() - 1)
	_buttons[_focus].grab_focus()


func _clear_choices() -> void:
	for b in _buttons:
		b.queue_free()
	_buttons.clear()
	if choices_box:
		choices_box.visible = false
	if timer_bar:
		timer_bar.visible = false
	_timeout = 0.0


func _process(delta: float) -> void:
	if _timeout > 0.0 and runner and runner.waiting_choice:
		_time_left -= delta
		timer_bar.value = maxf(0.0, _time_left / _timeout) * 100.0
		if _time_left <= 0.0:
			_timeout = 0.0
			_clear_choices()
			runner.choose_timeout()
	if _auto_left >= 0.0:
		_auto_left -= delta
		if _auto_left < 0.0 and auto_advance:
			press()


func _unhandled_input(event: InputEvent) -> void:
	if not input_enabled or not visible or not runner or not runner.running:
		return
	if runner.waiting_choice:
		var k := event as InputEventKey
		if k and k.pressed and k.keycode >= KEY_1 and k.keycode <= KEY_9:
			_pick(k.keycode - KEY_1)
			get_viewport().set_input_as_handled()
		elif event.is_action_pressed("nav_up"):
			_set_focus(_focus - 1)
			get_viewport().set_input_as_handled()
		elif event.is_action_pressed("nav_down"):
			_set_focus(_focus + 1)
			get_viewport().set_input_as_handled()
		elif event.is_action_pressed("confirm"):
			_pick(_focus)
			get_viewport().set_input_as_handled()
		return
	var mb := event as InputEventMouseButton
	if (mb and mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT) or event.is_action_pressed("confirm") or event.is_action_pressed("interact"):
		press()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("auto_advance"):
		toggle_auto()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("skip"):
		skip()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("history"):
		history_requested.emit()
		get_viewport().set_input_as_handled()


## Cria a barra de tempo das escolhas.
func _make_timer_bar() -> ProgressBar:
	var t := ProgressBar.new()
	t.show_percentage = false
	t.max_value = 100.0
	t.value = 100.0
	t.custom_minimum_size = Vector2(0, 10)
	var fill := StyleBoxFlat.new()
	fill.bg_color = Color(1, 0.75, 0.3)
	t.add_theme_stylebox_override("fill", fill)
	t.visible = false
	return t


func _make_label() -> TypewriterLabel:
	var l := TypewriterLabel.new()
	l.add_theme_font_size_override("normal_font_size", font_size)
	l.add_theme_font_size_override("bold_font_size", font_size)
	l.add_theme_font_size_override("italics_font_size", font_size)
	l.add_theme_color_override("default_color", Color(0.97, 0.95, 0.9))
	return l
