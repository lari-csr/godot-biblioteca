class_name PauseMenu
extends CanvasLayer
## Pausa (Esc / Start): continuar, salvar, carregar e voltar ao menu.
## Não salva sozinho: avisa por sinais e a fase faz o trabalho.

signal save_requested
signal load_requested
signal paused_changed(is_paused: bool)

@export_file("*.tscn") var main_menu_scene := "res://menu/main_menu.tscn"

## Tem save para carregar? A fase troca isto (o menu não conhece o autoload).
var has_save_check: Callable = func() -> bool: return true

var _first: Button
var _load: Button
var _note: Label
var _mouse_before := Input.MOUSE_MODE_VISIBLE


func _ready() -> void:
	layer = 10
	process_mode = Node.PROCESS_MODE_ALWAYS  # funciona com o jogo pausado
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.45)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(dim)
	var v := MenuUI.panel(dim, "Pausa")
	_first = MenuUI.button(v, "Continuar", close)
	MenuUI.button(v, "Salvar", func() -> void: save_requested.emit())
	_load = MenuUI.button(v, "Carregar", func() -> void: load_requested.emit())
	MenuUI.button(v, "Menu inicial", _to_menu)
	_note = MenuUI.note(v, "")
	MenuUI.note(v, "Esc / Start: continuar")
	visible = false


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		if visible:
			close()
		else:
			open()
		get_viewport().set_input_as_handled()


func open() -> void:
	if visible:
		return
	_mouse_before = Input.mouse_mode
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	visible = true
	get_tree().paused = true
	_note.text = ""
	_load.disabled = not has_save_check.call()
	_first.grab_focus()
	paused_changed.emit(true)


func close() -> void:
	if not visible:
		return
	visible = false
	get_tree().paused = false
	Input.mouse_mode = _mouse_before
	paused_changed.emit(false)


func is_open() -> bool:
	return visible


## Mensagem embaixo dos botões ("Jogo salvo").
func set_note(text: String) -> void:
	_note.text = text


func _to_menu() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file.call_deferred(main_menu_scene)
