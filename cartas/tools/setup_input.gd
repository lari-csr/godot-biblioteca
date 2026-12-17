extends SceneTree
# Cria as ações do Input Map no project.godot.
# godot --headless --path . -s res://tools/setup_input.gd
# (O mouse é lido direto, sem ação.)

func key(code: Key) -> InputEventKey:
	var e := InputEventKey.new()
	e.physical_keycode = code
	return e

func joy(button: JoyButton) -> InputEventJoypadButton:
	var e := InputEventJoypadButton.new()
	e.button_index = button
	return e

func axis(a: JoyAxis, dir: float) -> InputEventJoypadMotion:
	var e := InputEventJoypadMotion.new()
	e.axis = a
	e.axis_value = dir
	return e

func _init() -> void:
	var actions := {
		"nav_left": [key(KEY_LEFT), key(KEY_A), joy(JOY_BUTTON_DPAD_LEFT), axis(JOY_AXIS_LEFT_X, -1.0)],
		"nav_right": [key(KEY_RIGHT), key(KEY_D), joy(JOY_BUTTON_DPAD_RIGHT), axis(JOY_AXIS_LEFT_X, 1.0)],
		"nav_up": [key(KEY_UP), key(KEY_W), joy(JOY_BUTTON_DPAD_UP), axis(JOY_AXIS_LEFT_Y, -1.0)],
		"nav_down": [key(KEY_DOWN), key(KEY_S), joy(JOY_BUTTON_DPAD_DOWN), axis(JOY_AXIS_LEFT_Y, 1.0)],
		"confirm": [key(KEY_ENTER), key(KEY_SPACE), key(KEY_KP_ENTER), joy(JOY_BUTTON_A)],
		"cancel": [key(KEY_ESCAPE), key(KEY_BACKSPACE), joy(JOY_BUTTON_B)],
		"end_turn": [key(KEY_E), joy(JOY_BUTTON_Y)],
		"view_discard": [key(KEY_TAB), joy(JOY_BUTTON_X)],
		"debug_draw": [key(KEY_F1), joy(JOY_BUTTON_BACK)],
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
