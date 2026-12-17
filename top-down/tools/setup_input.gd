extends SceneTree
# Gera as ações do Input Map no project.godot (teclado + controle). Roda uma vez.
# godot --headless --path . -s res://tools/setup_input.gd

func key(code: Key) -> InputEventKey:
	var e := InputEventKey.new()
	e.physical_keycode = code
	e.device = -1
	return e

func pad(btn: JoyButton) -> InputEventJoypadButton:
	var e := InputEventJoypadButton.new()
	e.button_index = btn
	e.device = -1
	return e

func axis(a: JoyAxis, v: float) -> InputEventJoypadMotion:
	var e := InputEventJoypadMotion.new()
	e.axis = a
	e.axis_value = v
	e.device = -1
	return e

func _init() -> void:
	var actions := {
		"move_left": [key(KEY_A), key(KEY_LEFT), pad(JOY_BUTTON_DPAD_LEFT), axis(JOY_AXIS_LEFT_X, -1.0)],
		"move_right": [key(KEY_D), key(KEY_RIGHT), pad(JOY_BUTTON_DPAD_RIGHT), axis(JOY_AXIS_LEFT_X, 1.0)],
		"move_up": [key(KEY_W), key(KEY_UP), pad(JOY_BUTTON_DPAD_UP), axis(JOY_AXIS_LEFT_Y, -1.0)],
		"move_down": [key(KEY_S), key(KEY_DOWN), pad(JOY_BUTTON_DPAD_DOWN), axis(JOY_AXIS_LEFT_Y, 1.0)],
		"attack": [key(KEY_J), key(KEY_Z), pad(JOY_BUTTON_X)],
		"dodge": [key(KEY_SPACE), key(KEY_K), key(KEY_X), pad(JOY_BUTTON_B)],
		"interact": [key(KEY_E), key(KEY_L), key(KEY_C), pad(JOY_BUTTON_A)],
		"block": [key(KEY_Q), key(KEY_I), pad(JOY_BUTTON_RIGHT_SHOULDER)],
		"skill_1": [key(KEY_R), key(KEY_U), pad(JOY_BUTTON_Y)],
		"skill_2": [key(KEY_F), key(KEY_O), axis(JOY_AXIS_TRIGGER_RIGHT, 1.0)],
		"skill_3": [key(KEY_G), key(KEY_P), axis(JOY_AXIS_TRIGGER_LEFT, 1.0)],
		"run": [key(KEY_SHIFT), pad(JOY_BUTTON_LEFT_STICK)],
		"crouch": [key(KEY_CTRL), key(KEY_V), pad(JOY_BUTTON_RIGHT_STICK)],
		"throw": [key(KEY_T), key(KEY_H), pad(JOY_BUTTON_LEFT_SHOULDER)],
		"new_dungeon": [key(KEY_F2)],
		"menu": [key(KEY_ESCAPE), pad(JOY_BUTTON_START)],
	}
	# Tela cheia: F11 (autoload ScreenMode).
	actions["toggle_fullscreen"] = [key(KEY_F11)]
	for a: String in actions:
		ProjectSettings.set_setting("input/" + a, {"deadzone": 0.3, "events": actions[a]})
	# Abre maximizado; o jogo é desenhado na resolução da janela.
	ProjectSettings.set_setting("display/window/size/mode", DisplayServer.WINDOW_MODE_MAXIMIZED)
	ProjectSettings.set_setting("autoload/ScreenMode", "*res://screen_mode/screen_mode.gd")
	ProjectSettings.set_setting("layer_names/2d_physics/layer_8", "aliado")
	ProjectSettings.save()
	quit()
