extends SceneTree
# Cria as ações do Input Map no project.godot.
# godot --headless --path . -s res://tools/setup_input.gd

func key(code: Key) -> InputEventKey:
	var e := InputEventKey.new()
	e.physical_keycode = code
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

func mouse(button: MouseButton) -> InputEventMouseButton:
	var e := InputEventMouseButton.new()
	e.button_index = button
	return e

func _init() -> void:
	var actions := {
		"move_left": [key(KEY_A), key(KEY_LEFT), pad(JOY_BUTTON_DPAD_LEFT), axis(JOY_AXIS_LEFT_X, -1.0)],
		"move_right": [key(KEY_D), key(KEY_RIGHT), pad(JOY_BUTTON_DPAD_RIGHT), axis(JOY_AXIS_LEFT_X, 1.0)],
		"move_up": [key(KEY_W), key(KEY_UP), pad(JOY_BUTTON_DPAD_UP), axis(JOY_AXIS_LEFT_Y, -1.0)],
		"move_down": [key(KEY_S), key(KEY_DOWN), pad(JOY_BUTTON_DPAD_DOWN), axis(JOY_AXIS_LEFT_Y, 1.0)],
		"aim_left": [axis(JOY_AXIS_RIGHT_X, -1.0)],
		"aim_right": [axis(JOY_AXIS_RIGHT_X, 1.0)],
		"aim_up": [axis(JOY_AXIS_RIGHT_Y, -1.0)],
		"aim_down": [axis(JOY_AXIS_RIGHT_Y, 1.0)],
		"shoot": [mouse(MOUSE_BUTTON_LEFT), key(KEY_J), axis(JOY_AXIS_TRIGGER_RIGHT, 1.0)],
		"dash": [key(KEY_SPACE), key(KEY_SHIFT), mouse(MOUSE_BUTTON_RIGHT), pad(JOY_BUTTON_A), axis(JOY_AXIS_TRIGGER_LEFT, 1.0)],
		"reload": [key(KEY_R), pad(JOY_BUTTON_X)],
		"next_weapon": [mouse(MOUSE_BUTTON_WHEEL_DOWN), key(KEY_E), pad(JOY_BUTTON_RIGHT_SHOULDER)],
		"prev_weapon": [mouse(MOUSE_BUTTON_WHEEL_UP), key(KEY_Q), pad(JOY_BUTTON_LEFT_SHOULDER)],
		"weapon_1": [key(KEY_1)],
		"weapon_2": [key(KEY_2)],
		"weapon_3": [key(KEY_3)],
		"weapon_4": [key(KEY_4)],
		"debug_waves": [key(KEY_F1), pad(JOY_BUTTON_BACK)],
	}
	# Tela cheia: F11 (autoload ScreenMode).
	actions["toggle_fullscreen"] = [key(KEY_F11)]
	for a: String in actions:
		ProjectSettings.set_setting("input/" + a, {"deadzone": 0.3, "events": actions[a]})
	# Abre maximizado; o jogo é desenhado na resolução da janela.
	ProjectSettings.set_setting("display/window/size/mode", DisplayServer.WINDOW_MODE_MAXIMIZED)
	ProjectSettings.set_setting("autoload/ScreenMode", "*res://screen_mode/screen_mode.gd")
	print("ações: ", error_string(ProjectSettings.save()))
	quit()
