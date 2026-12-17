extends Control
## Menu inicial: escolhe a fase de teste ou a masmorra aleatória.

@export_file("*.tscn") var test_level: String = "res://level/test_level.tscn"
@export_file("*.tscn") var dungeon: String = "res://dungeon/dungeon.tscn"


func _ready() -> void:
	var bg := ColorRect.new()
	bg.color = Color(0.08, 0.08, 0.13)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	var box := VBoxContainer.new()
	box.position = Vector2(220, 90)
	box.size = Vector2(200, 180)
	box.add_theme_constant_override("separation", 10)
	add_child(box)
	var title := Label.new()
	title.text = "Mecânicas top-down"
	title.add_theme_font_size_override("font_size", 16)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(title)
	_button(box, "Fase de teste (11 salas)", test_level)
	_button(box, "Masmorra aleatória", dungeon)
	var hint := Label.new()
	hint.text = "Esc volta para este menu.\nNa masmorra, F2 gera outra."
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.modulate = Color(0.75, 0.8, 0.9)
	box.add_child(hint)
	(box.get_child(1) as Button).grab_focus()


func _button(parent: Node, text: String, scene: String) -> void:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(200, 26)
	b.pressed.connect(func() -> void: get_tree().change_scene_to_file(scene))
	parent.add_child(b)
