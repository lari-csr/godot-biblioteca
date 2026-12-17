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
		"build_1": [key(KEY_1)],
		"build_2": [key(KEY_2)],
		"build_3": [key(KEY_3)],
		"build_4": [key(KEY_4)],
		"build_5": [key(KEY_5)],
		"upgrade": [key(KEY_U)],
		"sell": [key(KEY_X), key(KEY_DELETE)],
		"cycle_target": [key(KEY_T)],
		"next_wave": [key(KEY_N)],
		"pause": [key(KEY_SPACE), key(KEY_P)],
		"speed": [key(KEY_F)],
		"cancel": [key(KEY_ESCAPE)],
		"debug_money": [key(KEY_F1)],
		"debug_skip": [key(KEY_F2)],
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
