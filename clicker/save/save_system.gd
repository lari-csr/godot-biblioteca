class_name SaveSystem
extends Node
## Salva o Economy em JSON a cada `interval` segundos e ao fechar o jogo.
## Ao carregar, calcula o tempo fora e dá o ganho offline (sinal `offline_returned`).

signal saved
signal loaded(data: Dictionary)
## seconds: tempo fora; gain: já somado aos pontos.
signal offline_returned(seconds: float, gain: Big)
## Antes de gravar: quem quiser põe dados extras em `data` (ex.: opções).
signal saving(data: Dictionary)

@export var economy: Economy
@export var path: String = "user://clicker_save.json"
## Segundos entre salvamentos automáticos.
@export var interval: float = 5.0
@export var load_on_ready: bool = true

var _t: float = 0.0


func _ready() -> void:
	if load_on_ready:
		load_game.call_deferred()


func _process(delta: float) -> void:
	_t += delta
	if _t >= interval:
		_t = 0.0
		save_game()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST or what == NOTIFICATION_APPLICATION_PAUSED \
			or what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		save_game()


func save_game() -> void:
	if economy == null:
		return
	var data := economy.to_dict()
	data["version"] = 1
	data["saved_at"] = Time.get_unix_time_from_system()
	saving.emit(data)
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f == null:
		push_warning("Não deu para salvar em %s" % path)
		return
	f.store_string(JSON.stringify(data, "\t"))
	saved.emit()


## Devolve false se não havia save.
func load_game() -> bool:
	if not FileAccess.file_exists(path):
		return false
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if not parsed is Dictionary:
		push_warning("Save inválido: %s" % path)
		return false
	var data: Dictionary = parsed
	economy.from_dict(data)
	loaded.emit(data)
	var away := Time.get_unix_time_from_system() - float(data.get("saved_at", 0.0))
	give_offline(away)
	return true


## Dá o ganho de `seconds` fora (também usado pela tecla de debug).
func give_offline(seconds: float) -> void:
	if seconds < economy.config.offline_min_seconds:
		return
	var gain := economy.offline_gain(seconds)
	if gain.is_zero():
		return
	economy.earn(gain)
	offline_returned.emit(seconds, gain)


func delete_save() -> void:
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
