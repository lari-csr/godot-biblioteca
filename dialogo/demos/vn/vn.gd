extends Node
## Demo de visual novel: cenário, dois personagens, caixa de texto,
## escolhas que mudam a afinidade e dois finais.

@export_file("*.json") var dialogue_path: String = "res://data/dialogues/vn.json"
@export var left_character: CharacterData
@export var right_character: CharacterData
@export_file("*.tscn") var menu_scene: String = "res://menu/main_menu.tscn"

var runner: DialogueRunner
var box: DialogueBox
var history: HistoryPanel
var debug: DebugVars
var background: VNBackground
var left: Portrait
var right: Portrait

var _end_panel: Panel


func _ready() -> void:
	Settings.load_settings()
	background = VNBackground.new()
	background.set_anchors_preset(Control.PRESET_FULL_RECT)
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(background)
	left = _stage(left_character, Vector2(140, 90))
	right = _stage(right_character, Vector2(840, 90))
	runner = DialogueRunner.new()
	runner.characters.assign([left_character, right_character])
	runner.event_triggered.connect(_on_event)
	runner.line_started.connect(_on_line)
	add_child(runner)
	var ui := CanvasLayer.new()
	ui.layer = 10
	add_child(ui)
	box = DialogueBox.new()
	box.show_portrait = false
	box.runner = runner
	box.history_requested.connect(func() -> void: history.toggle(runner.state.history))
	ui.add_child(box)
	_end_panel = Panel.new()
	_end_panel.position = Vector2(390, 180)
	_end_panel.size = Vector2(500, 300)
	_end_panel.visible = false
	ui.add_child(_end_panel)
	history = HistoryPanel.new()
	add_child(history)
	debug = DebugVars.new()
	add_child(debug)
	debug.state = runner.state
	runner.start(dialogue_path)


func _stage(ch: CharacterData, pos: Vector2) -> Portrait:
	var p := Portrait.new()
	p.character = ch
	p.bust = true
	p.position = pos
	p.size = Vector2(300, 480)
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.dimmed = true
	add_child(p)
	return p


## Quem fala fica aceso e mostra a expressão; o outro escurece.
func _on_line(line: DialogueLine) -> void:
	for p in [left, right]:
		var speaking: bool = line.character != null and p.character == line.character
		p.dimmed = not speaking
		if speaking:
			p.mood = line.mood


func _process(_delta: float) -> void:
	for p in [left, right]:
		p.talking = not p.dimmed and box.label.is_typing()


func _on_event(event_name: String, args: Array) -> void:
	match event_name:
		"background":
			background.time_of_day = str(args[0])
		"play_sound":
			Sfx.play(str(args[0]))
		"ending":
			_show_ending(str(args[0]))


func _show_ending(id: String) -> void:
	Sfx.play("end")
	await get_tree().create_timer(0.3).timeout
	var endings: Dictionary = runner.data.get("endings", {})
	_end_panel.visible = true
	var t := Label.new()
	t.text = Settings.pick(endings.get(id, id))
	t.position = Vector2(0, 30)
	t.size = Vector2(500, 40)
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	t.add_theme_font_size_override("font_size", 28)
	_end_panel.add_child(t)
	var aff := Label.new()
	var lines := []
	for ch in [left_character, right_character]:
		var a := runner.state.aff(ch.id)
		var heart := "♥".repeat(clampi(a, 0, 5)) if a > 0 else "-"
		lines.append("%s: %s (%+d)" % [ch.display_name, heart, a])
	aff.text = tr("DEBUG_AFFINITY") + "\n" + "\n".join(lines)
	aff.position = Vector2(0, 100)
	aff.size = Vector2(500, 100)
	aff.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	aff.add_theme_font_size_override("font_size", 20)
	_end_panel.add_child(aff)
	var again := _button("BTN_AGAIN", Vector2(70, 220), func() -> void: get_tree().reload_current_scene())
	_button("BTN_MENU", Vector2(270, 220), _go_menu)
	again.grab_focus()


func _button(key: String, pos: Vector2, cb: Callable) -> Button:
	var b := Button.new()
	b.text = key
	b.position = pos
	b.size = Vector2(160, 44)
	b.add_theme_font_size_override("font_size", 18)
	b.pressed.connect(cb)
	_end_panel.add_child(b)
	return b


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("cancel") and not history.visible:
		_go_menu()


func _go_menu() -> void:
	get_tree().change_scene_to_file(menu_scene)
