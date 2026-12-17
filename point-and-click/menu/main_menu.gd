extends Control
## Menu das demos. Monta os botões por código.

@export_file("*.tscn") var escape_scene: String = "res://demos/escape_room/escape_room.tscn"
@export_file("*.tscn") var hidden_scene: String = "res://demos/hidden_objects/hidden_objects.tscn"
@export var save_path: String = "user://adventure.cfg"


func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	var bg := ColorRect.new()
	bg.color = Color(0.12, 0.1, 0.14)
	bg.size = Vector2(640, 360)
	add_child(bg)
	_label("Apontar e clicar", 20, Vector2(0, 30))
	var y := 90.0
	_button("Sala de fuga (nova)", y, func() -> void:
		Adventure.continue_requested = false
		get_tree().change_scene_to_file(escape_scene))
	var cont := _button("Continuar sala de fuga", y + 34, func() -> void:
		Adventure.continue_requested = true
		get_tree().change_scene_to_file(escape_scene))
	cont.disabled = not FileAccess.file_exists(save_path)
	_button("Objetos escondidos", y + 68, func() -> void:
		get_tree().change_scene_to_file(hidden_scene))
	if OS.get_name() != "Web":
		_button("Sair", y + 102, func() -> void: get_tree().quit())
	_label("Esq: interagir   Dir: olhar   J: diário   H: dica   F1: áreas clicáveis   Esc: voltar", 9, Vector2(0, 320))


func _button(text: String, y: float, on_press: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.position = Vector2(220, y)
	b.size = Vector2(200, 26)
	b.add_theme_font_size_override("font_size", 11)
	b.pressed.connect(on_press)
	add_child(b)
	return b


func _label(text: String, font_size: int, pos: Vector2) -> void:
	var l := Label.new()
	l.text = text
	l.position = pos
	l.size = Vector2(640, 24)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", font_size)
	add_child(l)
