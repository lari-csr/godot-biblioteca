extends Node
## Autoload "Settings": volumes e tela cheia, salvos em user://settings.cfg.
## Depende do autoload Audio (que precisa vir antes na lista de autoloads).
## F11 (ação toggle_fullscreen) também liga e desliga a tela cheia.

signal fullscreen_changed(on: bool)

const PATH := "user://settings.cfg"

var music_volume := 0.7
var sfx_volume := 0.8
var fullscreen := false


func _ready() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(PATH) == OK:
		music_volume = cfg.get_value("audio", "music", music_volume)
		sfx_volume = cfg.get_value("audio", "sfx", sfx_volume)
		fullscreen = cfg.get_value("video", "fullscreen", fullscreen)
	process_mode = Node.PROCESS_MODE_ALWAYS  # F11 funciona com o jogo pausado
	apply()


func _input(event: InputEvent) -> void:
	if InputMap.has_action(&"toggle_fullscreen") and event.is_action_pressed(&"toggle_fullscreen") \
			and not event.is_echo():
		set_fullscreen(not fullscreen)
		get_viewport().set_input_as_handled()


func apply() -> void:
	Audio.set_volume(Audio.MUSIC_BUS, music_volume)
	Audio.set_volume(Audio.SFX_BUS, sfx_volume)
	_apply_fullscreen()


func set_music_volume(v: float) -> void:
	music_volume = clampf(v, 0.0, 1.0)
	Audio.set_volume(Audio.MUSIC_BUS, music_volume)
	save()


func set_sfx_volume(v: float) -> void:
	sfx_volume = clampf(v, 0.0, 1.0)
	Audio.set_volume(Audio.SFX_BUS, sfx_volume)
	save()


func set_fullscreen(on: bool) -> void:
	fullscreen = on
	_apply_fullscreen()
	save()
	fullscreen_changed.emit(on)


func _apply_fullscreen() -> void:
	var mode := DisplayServer.window_get_mode()
	var is_full := mode == DisplayServer.WINDOW_MODE_FULLSCREEN or mode == DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN
	if fullscreen and not is_full:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	elif not fullscreen and is_full:
		# Sai da tela cheia para a janela maximizada (o modo com que o jogo abre).
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_MAXIMIZED)


func save() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("audio", "music", music_volume)
	cfg.set_value("audio", "sfx", sfx_volume)
	cfg.set_value("video", "fullscreen", fullscreen)
	cfg.save(PATH)
