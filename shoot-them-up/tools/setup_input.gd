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

func _init() -> void:
	var actions := {
		"move_left": [key(KEY_LEFT), key(KEY_A), pad(JOY_BUTTON_DPAD_LEFT), axis(JOY_AXIS_LEFT_X, -1.0)],
		"move_right": [key(KEY_RIGHT), key(KEY_D), pad(JOY_BUTTON_DPAD_RIGHT), axis(JOY_AXIS_LEFT_X, 1.0)],
		"move_up": [key(KEY_UP), key(KEY_W), pad(JOY_BUTTON_DPAD_UP), axis(JOY_AXIS_LEFT_Y, -1.0)],
		"move_down": [key(KEY_DOWN), key(KEY_S), pad(JOY_BUTTON_DPAD_DOWN), axis(JOY_AXIS_LEFT_Y, 1.0)],
		"shoot": [key(KEY_Z), key(KEY_J), pad(JOY_BUTTON_A), axis(JOY_AXIS_TRIGGER_RIGHT, 1.0)],
		"focus": [key(KEY_SHIFT), key(KEY_L), pad(JOY_BUTTON_X), pad(JOY_BUTTON_RIGHT_SHOULDER)],
		"bomb": [key(KEY_X), key(KEY_K), pad(JOY_BUTTON_B)],
		"restart": [key(KEY_ENTER), key(KEY_KP_ENTER), pad(JOY_BUTTON_START)],
		"debug_invincible": [key(KEY_F1)],
		"debug_boss": [key(KEY_F2)],
		"debug_hitboxes": [key(KEY_F3)],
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
