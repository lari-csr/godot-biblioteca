extends SceneTree
# Cria as ações do Input Map no project.godot.
# godot --headless --path . -s res://tools/setup_input.gd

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
		"move_left": [key(KEY_A), key(KEY_LEFT), joy(JOY_BUTTON_DPAD_LEFT), axis(JOY_AXIS_LEFT_X, -1.0)],
		"move_right": [key(KEY_D), key(KEY_RIGHT), joy(JOY_BUTTON_DPAD_RIGHT), axis(JOY_AXIS_LEFT_X, 1.0)],
		"move_up": [key(KEY_W), key(KEY_UP), joy(JOY_BUTTON_DPAD_UP), axis(JOY_AXIS_LEFT_Y, -1.0)],
		"move_down": [key(KEY_S), key(KEY_DOWN), joy(JOY_BUTTON_DPAD_DOWN), axis(JOY_AXIS_LEFT_Y, 1.0)],
		"attack": [key(KEY_SPACE), joy(JOY_BUTTON_X)],
		"interact": [key(KEY_E), joy(JOY_BUTTON_A)],
		"skill_1": [key(KEY_1)],
		"skill_2": [key(KEY_2)],
		"skill_3": [key(KEY_3)],
		"skill_4": [key(KEY_4)],
		"potion": [key(KEY_Q), joy(JOY_BUTTON_Y)],
		"inventory": [key(KEY_I), key(KEY_C), key(KEY_TAB), joy(JOY_BUTTON_BACK)],
		"skills": [key(KEY_K)],
		"journal": [key(KEY_J)],
		"cancel": [key(KEY_ESCAPE), joy(JOY_BUTTON_B)],
		"quick_save": [key(KEY_F5)],
		"quick_load": [key(KEY_F9)],
		"debug_give": [key(KEY_F1)],
		"debug_time": [key(KEY_F2)],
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
