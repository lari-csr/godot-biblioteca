extends Control
## Menu: três demos, idioma, velocidade do texto e apagar progresso.

@export_file("*.tscn") var vn_scene: String = "res://demos/vn/vn.tscn"
@export_file("*.tscn") var npc_scene: String = "res://demos/npc_map/npc_map.tscn"
@export_file("*.tscn") var quiz_scene: String = "res://demos/quiz/quiz_demo.tscn"
## Arquivos de progresso apagados pelo botão.
@export var save_files: PackedStringArray = ["user://npc_state.cfg"]

var _speed: OptionButton


func _ready() -> void:
	Settings.load_settings()
	var bg := ColorRect.new()
	bg.color = Color(0.11, 0.1, 0.16)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	_label("MENU_TITLE", 44, 70)
	var first := _button("MENU_VN", 170, func() -> void: _go(vn_scene))
	_button("MENU_NPC", 228, func() -> void: _go(npc_scene))
	_button("MENU_QUIZ", 286, func() -> void: _go(quiz_scene))
	_button("MENU_LANGUAGE", 364, _toggle_language)
	_speed = OptionButton.new()
	for key in ["SPEED_SLOW", "SPEED_NORMAL", "SPEED_FAST"]:
		_speed.add_item(key)
	_speed.selected = 0 if Settings.text_speed < 0.9 else (2 if Settings.text_speed > 1.1 else 1)
	_speed.position = Vector2(490, 422)
	_speed.size = Vector2(300, 44)
	_speed.add_theme_font_size_override("font_size", 18)
	_speed.item_selected.connect(_on_speed)
	add_child(_speed)
	var sl := Label.new()
	sl.text = "MENU_SPEED"
	sl.position = Vector2(290, 430)
	sl.size = Vector2(190, 30)
	sl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	add_child(sl)
	_button("MENU_RESET", 480, _reset)
	if OS.get_name() != "Web":
		_button("MENU_QUIT", 558, func() -> void: get_tree().quit())
	_label("MENU_CONTROLS", 13, 670)
	first.grab_focus()


func _button(key: String, y: float, cb: Callable) -> Button:
	var b := Button.new()
	b.text = key
	b.position = Vector2(490, y)
	b.size = Vector2(300, 46)
	b.add_theme_font_size_override("font_size", 20)
	b.pressed.connect(cb)
	add_child(b)
	return b


func _label(key: String, font_size: int, y: float) -> void:
	var l := Label.new()
	l.text = key
	l.position = Vector2(0, y)
	l.size = Vector2(1280, font_size + 20)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", font_size)
	add_child(l)


func _go(scene: String) -> void:
	Sfx.play("confirm")
	get_tree().change_scene_to_file(scene)


func _toggle_language() -> void:
	var i := Settings.LANGUAGES.find(Settings.language)
	Settings.set_language(Settings.LANGUAGES[(i + 1) % Settings.LANGUAGES.size()])
	Sfx.play("select")


func _on_speed(i: int) -> void:
	Settings.text_speed = [0.5, 1.0, 2.0][i]
	Settings.save()
	Sfx.play("select")


func _reset() -> void:
	for f in save_files:
		if FileAccess.file_exists(f):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(f))
	Sfx.play("door")
