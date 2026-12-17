extends SceneTree
# Gera as ações do Input Map no project.godot (teclado + controle). Roda uma vez.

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
		"jump": [key(KEY_SPACE), key(KEY_W), key(KEY_UP), pad(JOY_BUTTON_A)],
		"pause": [key(KEY_ESCAPE), key(KEY_P), pad(JOY_BUTTON_START)],
	}
	# Tela cheia: F11 (autoload Settings).
	actions["toggle_fullscreen"] = [key(KEY_F11)]
	for a: String in actions:
		ProjectSettings.set_setting("input/" + a, {"deadzone": 0.3, "events": actions[a]})
	# Abre maximizado; o jogo é desenhado na resolução da janela.
	ProjectSettings.set_setting("display/window/size/mode", DisplayServer.WINDOW_MODE_MAXIMIZED)
	ProjectSettings.save()
	quit()
