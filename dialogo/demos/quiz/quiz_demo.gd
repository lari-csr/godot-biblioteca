extends Node
## Demo do quiz: 10 perguntas do JSON, com tempo, explicação e revisão.

@export_file("*.json") var quiz_path: String = "res://data/quiz/quiz.json"
@export_file("*.tscn") var menu_scene: String = "res://menu/main_menu.tscn"

var view: QuizView


func _ready() -> void:
	Settings.load_settings()
	var bg := ColorRect.new()
	bg.color = Color(0.12, 0.14, 0.22)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	view = QuizView.new()
	view.quiz_path = quiz_path
	view.answered.connect(func(right: bool) -> void: Sfx.play("right" if right else "wrong"))
	view.finished.connect(func(_s: int, _t: int) -> void: Sfx.play("end"))
	view.menu_requested.connect(func() -> void: get_tree().change_scene_to_file(menu_scene))
	add_child(view)
