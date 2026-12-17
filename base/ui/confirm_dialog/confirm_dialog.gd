extends CanvasLayer
## Caixa "Tem certeza?" reutilizável: chame open() e ouça os sinais confirmed e canceled.
## Esc/B responde "Não". O foco começa em "Não" para ninguém sair sem querer.

signal confirmed
signal canceled

@export_multiline var message := "Tem certeza?"
@export var yes_text := "Sim"
@export var no_text := "Não"

var _return_focus: Control

@onready var _root: Control = $Root
@onready var _message: Label = %Message
@onready var _yes: Button = %YesButton
@onready var _no: Button = %NoButton


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_root.hide()
	_yes.text = yes_text
	_no.text = no_text
	_yes.pressed.connect(_answer.bind(true))
	_no.pressed.connect(_answer.bind(false))


## Mostra a caixa. text vazio usa a propriedade message.
func open(text := "") -> void:
	_message.text = text if text != "" else message
	_return_focus = get_viewport().gui_get_focus_owner()
	_root.show()
	_no.grab_focus()


func is_open() -> bool:
	return _root.visible


func _unhandled_input(event: InputEvent) -> void:
	if _root.visible and event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_answer(false)


func _answer(yes: bool) -> void:
	_root.hide()
	if yes:
		confirmed.emit()
		return
	# Devolve o foco para quem abriu a caixa (teclado/controle continuam funcionando).
	if is_instance_valid(_return_focus) and _return_focus.is_visible_in_tree():
		_return_focus.grab_focus()
	canceled.emit()
