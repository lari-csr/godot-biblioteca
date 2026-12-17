extends Control
## Tela de texto com botão Voltar (créditos, como jogar). ui_cancel também volta.

@export_file("*.tscn") var back_scene := "res://ui/main_menu/main_menu.tscn"

@onready var _back: Button = %BackButton


func _ready() -> void:
	_back.pressed.connect(_go_back)
	_back.grab_focus()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_go_back()


func _go_back() -> void:
	Transition.change_scene(back_scene)
