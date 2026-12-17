extends CanvasLayer
## Menu de pausa: Continuar, Salvar, Carregar, Opções, Menu principal.
## Abre com a ação "pause". Emite save_requested: quem salva é a fase.

signal save_requested
signal load_requested

@export var main_menu_scene := "res://ui/main_menu/main_menu.tscn"

var enabled := true ## A fase desliga depois do game over/vitória.

@onready var _root: Control = $Root
@onready var _resume: Button = %ResumeButton
@onready var _save: Button = %SaveButton
@onready var _load: Button = %LoadButton
@onready var _options_btn: Button = %OptionsButton
@onready var _menu: Button = %MenuButton
@onready var _message: Label = %Message
@onready var _options: Control = $OptionsMenu


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_root.hide()
	_resume.pressed.connect(resume)
	_save.pressed.connect(func() -> void: save_requested.emit())
	_load.pressed.connect(func() -> void: load_requested.emit())
	_options_btn.pressed.connect(_open_options)
	_menu.pressed.connect(func() -> void: Transition.change_scene(main_menu_scene))
	_options.closed.connect(_on_options_closed)


func _unhandled_input(event: InputEvent) -> void:
	if not enabled or Transition.busy:
		return
	if event.is_action_pressed("pause"):
		get_viewport().set_input_as_handled()
		if get_tree().paused:
			if _options.visible:
				_options.close()
			resume()
		else:
			pause()
	elif get_tree().paused and _root.visible and event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		resume()


func pause() -> void:
	get_tree().paused = true
	_message.text = ""
	_load.disabled = not Save.has_save()
	_root.show()
	_resume.grab_focus()


func resume() -> void:
	_root.hide()
	get_tree().paused = false


func show_message(text: String) -> void:
	_message.text = text
	_load.disabled = not Save.has_save()


func _open_options() -> void:
	_root.hide()
	_options.open()


func _on_options_closed() -> void:
	_root.show()
	_options_btn.grab_focus()
