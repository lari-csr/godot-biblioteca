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

func mouse(btn: MouseButton) -> InputEventMouseButton:
	var e := InputEventMouseButton.new()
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
		"move_left": [key(KEY_A), key(KEY_LEFT), axis(JOY_AXIS_LEFT_X, -1.0)],
		"move_right": [key(KEY_D), key(KEY_RIGHT), axis(JOY_AXIS_LEFT_X, 1.0)],
		"move_forward": [key(KEY_W), key(KEY_UP), axis(JOY_AXIS_LEFT_Y, -1.0)],
		"move_back": [key(KEY_S), key(KEY_DOWN), axis(JOY_AXIS_LEFT_Y, 1.0)],
		"look_left": [axis(JOY_AXIS_RIGHT_X, -1.0)],
		"look_right": [axis(JOY_AXIS_RIGHT_X, 1.0)],
		"look_up": [axis(JOY_AXIS_RIGHT_Y, -1.0)],
		"look_down": [axis(JOY_AXIS_RIGHT_Y, 1.0)],
		"jump": [key(KEY_SPACE), pad(JOY_BUTTON_A)],
		"run": [key(KEY_SHIFT), pad(JOY_BUTTON_LEFT_STICK), pad(JOY_BUTTON_LEFT_SHOULDER)],
		"interact": [key(KEY_E), pad(JOY_BUTTON_X)],
		"attack": [mouse(MOUSE_BUTTON_LEFT), key(KEY_F), pad(JOY_BUTTON_RIGHT_SHOULDER), axis(JOY_AXIS_TRIGGER_RIGHT, 1.0)],
		"skip_time": [key(KEY_T), pad(JOY_BUTTON_BACK)],
		"crouch": [key(KEY_CTRL), key(KEY_C), pad(JOY_BUTTON_B)],
		"toggle_view": [key(KEY_V), pad(JOY_BUTTON_Y)],
		"toggle_bob": [key(KEY_B)],
		"release_mouse": [key(KEY_ALT)],
		"pause": [key(KEY_ESCAPE), pad(JOY_BUTTON_START)],
	}
	# Tela cheia: F11 (autoload ScreenMode).
	actions["toggle_fullscreen"] = [key(KEY_F11)]
	for a: String in actions:
		ProjectSettings.set_setting("input/" + a, {"deadzone": 0.2, "events": actions[a]})
	# Abre maximizado; o jogo é desenhado na resolução da janela.
	ProjectSettings.set_setting("display/window/size/mode", DisplayServer.WINDOW_MODE_MAXIMIZED)
	ProjectSettings.set_setting("autoload/ScreenMode", "*res://screen_mode/screen_mode.gd")
	var layers := ["mundo", "jogador", "inimigo", "objetos", "hurtbox_jogador", "hurtbox_inimigo", "interacao"]
	for i in layers.size():
		ProjectSettings.set_setting("layer_names/3d_physics/layer_%d" % (i + 1), layers[i])
	ProjectSettings.set_setting("layer_names/3d_render/layer_2", "corpo_jogador")
	# Autoloads globais: som e save. Menu inicial abre primeiro.
	ProjectSettings.set_setting("autoload/Sfx", "*res://sfx/sfx.gd")
	ProjectSettings.set_setting("autoload/SaveGame", "*res://save/save_game.gd")
	ProjectSettings.set_setting("application/run/main_scene", "res://menu/main_menu.tscn")
	ProjectSettings.save()
	quit()
