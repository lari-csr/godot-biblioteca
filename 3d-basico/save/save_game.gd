extends Node
## Autoload SaveGame: grava e lê um arquivo JSON em user://.
## Não sabe nada da fase: recebe e devolve um Dictionary.
## Vector3, Color etc. são guardados com JSON.from_native (voltam com o tipo certo).

signal saved
signal loaded

@export var path := "user://save_3d.json"

## Dados lidos pelo menu, esperando a fase abrir para aplicar.
var pending: Dictionary = {}


func has_save() -> bool:
	return FileAccess.file_exists(path)


func write(data: Dictionary) -> bool:
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f == null:
		push_warning("Não deu para salvar: " + error_string(FileAccess.get_open_error()))
		return false
	f.store_string(JSON.stringify(JSON.from_native(data), "\t"))
	f.close()
	saved.emit()
	return true


## Devolve {} se não houver save ou se o arquivo estiver estragado.
func read() -> Dictionary:
	if not has_save():
		return {}
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if parsed == null:
		push_warning("Save estragado: " + path)
		return {}
	var data: Variant = JSON.to_native(parsed)
	if not data is Dictionary:
		return {}
	loaded.emit()
	return data


func delete() -> void:
	if has_save():
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


## Lê o save e troca para a cena dele; a fase aplica `pending` no _ready.
func continue_game() -> bool:
	pending = read()
	if pending.is_empty():
		return false
	get_tree().change_scene_to_file.call_deferred(pending.get("scene", ProjectSettings.get_setting("application/run/main_scene")))
	return true


## Pega os dados esperando (e limpa).
func take_pending() -> Dictionary:
	var d := pending
	pending = {}
	return d
