extends Node
## Autoload "ScreenMode": F11 (ação toggle_fullscreen) liga e desliga a tela cheia.
## Ao sair da tela cheia, volta ao modo de antes (maximizada ou janela).
## Se a ação não existir no Input Map, é criada aqui com F11.

const ACTION := &"toggle_fullscreen"

var _before: DisplayServer.WindowMode = DisplayServer.WINDOW_MODE_MAXIMIZED


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS  # funciona com o jogo pausado
	if not InputMap.has_action(ACTION):
		var e := InputEventKey.new()
		e.physical_keycode = KEY_F11
		InputMap.add_action(ACTION)
		InputMap.action_add_event(ACTION, e)


func _input(event: InputEvent) -> void:
	if event.is_action_pressed(ACTION) and not event.is_echo():
		toggle()
		get_viewport().set_input_as_handled()


func is_fullscreen() -> bool:
	var mode := DisplayServer.window_get_mode()
	return mode == DisplayServer.WINDOW_MODE_FULLSCREEN or mode == DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN


func toggle() -> void:
	if is_fullscreen():
		DisplayServer.window_set_mode(_before)
	else:
		var mode := DisplayServer.window_get_mode()
		_before = DisplayServer.WINDOW_MODE_MAXIMIZED if mode == DisplayServer.WINDOW_MODE_MINIMIZED else mode
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
