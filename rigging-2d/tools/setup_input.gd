extends SceneTree
# Cria as ações do Input Map e as opções de janela no project.godot.
# godot --headless --path . -s res://tools/setup_input.gd

func key(code: Key) -> InputEventKey:
	var e := InputEventKey.new()
	e.physical_keycode = code
	return e

func _init() -> void:
	var actions := {
		"rig_next_joint": [key(KEY_S), key(KEY_DOWN), key(KEY_TAB)],
		"rig_prev_joint": [key(KEY_W), key(KEY_UP)],
		"rig_rotate_ccw": [key(KEY_Q), key(KEY_A), key(KEY_LEFT)],
		"rig_rotate_cw": [key(KEY_E), key(KEY_D), key(KEY_RIGHT)],
		"rig_toggle_skeleton": [key(KEY_H)],
	}
	# Tela cheia: F11 (autoload ScreenMode).
	actions["toggle_fullscreen"] = [key(KEY_F11)]
	for a: String in actions:
		ProjectSettings.set_setting("input/" + a, {"deadzone": 0.3, "events": actions[a]})
	# Abre maximizado; o jogo é desenhado na resolução da janela.
	ProjectSettings.set_setting("display/window/size/mode", DisplayServer.WINDOW_MODE_MAXIMIZED)
	ProjectSettings.set_setting("autoload/ScreenMode", "*res://screen_mode/screen_mode.gd")
	ProjectSettings.set_setting("application/config/name", "rigging-2d")
	ProjectSettings.set_setting("application/run/main_scene", "res://demo/rig_demo.tscn")
	ProjectSettings.set_setting("display/window/size/viewport_width", 1280)
	ProjectSettings.set_setting("display/window/size/viewport_height", 720)
	print("ações: ", error_string(ProjectSettings.save()))
	quit()
