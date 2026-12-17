extends SceneTree
# Cria as ações do Input Map no project.godot.
# godot --headless --path . -s res://tools/setup_input.gd

func key(code: Key, ctrl: bool = false, shift: bool = false) -> InputEventKey:
	var e := InputEventKey.new()
	e.physical_keycode = code
	e.ctrl_pressed = ctrl
	e.shift_pressed = shift
	return e

func pad(button: JoyButton) -> InputEventJoypadButton:
	var e := InputEventJoypadButton.new()
	e.button_index = button
	return e

func axis(a: JoyAxis, value: float) -> InputEventJoypadMotion:
	var e := InputEventJoypadMotion.new()
	e.axis = a
	e.axis_value = value
	return e

func _init() -> void:
	var actions := {
		"move_left": [key(KEY_LEFT), key(KEY_A), pad(JOY_BUTTON_DPAD_LEFT), axis(JOY_AXIS_LEFT_X, -1.0)],
		"move_right": [key(KEY_RIGHT), key(KEY_D), pad(JOY_BUTTON_DPAD_RIGHT), axis(JOY_AXIS_LEFT_X, 1.0)],
		"move_up": [key(KEY_UP), key(KEY_W), pad(JOY_BUTTON_DPAD_UP), axis(JOY_AXIS_LEFT_Y, -1.0)],
		"move_down": [key(KEY_DOWN), key(KEY_S), pad(JOY_BUTTON_DPAD_DOWN), axis(JOY_AXIS_LEFT_Y, 1.0)],
		"accept": [key(KEY_ENTER), key(KEY_SPACE), key(KEY_KP_ENTER), pad(JOY_BUTTON_A)],
		"rotate_back": [key(KEY_Q), pad(JOY_BUTTON_X)],
		"undo": [key(KEY_Z, true), pad(JOY_BUTTON_LEFT_SHOULDER)],
		"redo": [key(KEY_Y, true), key(KEY_Z, true, true), pad(JOY_BUTTON_RIGHT_SHOULDER)],
		"restart": [key(KEY_R), pad(JOY_BUTTON_Y)],
		"hint": [key(KEY_H), pad(JOY_BUTTON_BACK)],
		"back": [key(KEY_ESCAPE), pad(JOY_BUTTON_B), pad(JOY_BUTTON_START)],
		"debug_skip": [key(KEY_F1)],
	}
	# Tela cheia: F11 (autoload ScreenMode).
	actions["toggle_fullscreen"] = [key(KEY_F11)]
	for a: String in actions:
		ProjectSettings.set_setting("input/" + a, {"deadzone": 0.5, "events": actions[a]})
	# Abre maximizado; o jogo é desenhado na resolução da janela.
	ProjectSettings.set_setting("display/window/size/mode", DisplayServer.WINDOW_MODE_MAXIMIZED)
	ProjectSettings.set_setting("autoload/ScreenMode", "*res://screen_mode/screen_mode.gd")
	print("ações: ", error_string(ProjectSettings.save()))
	quit()
