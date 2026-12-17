class_name SaveGame
extends Node
## Salva e carrega vários componentes num JSON.
## Cada alvo precisa de to_dict() e from_dict(). A chave é o nome do nó
## (ou a metadata "save_key", se tiver).

signal saved
signal loaded
## Antes de gravar: ponha dados extras em `data` (ex.: posição do jogador).
signal saving(data: Dictionary)
signal loading(data: Dictionary)

@export var targets: Array[Node] = []
@export var path: String = "user://rpg_save.json"


func key_of(n: Node) -> String:
	return str(n.get_meta("save_key")) if n.has_meta("save_key") else String(n.name)


func save_game() -> bool:
	var data := {"version": 1}
	for n in targets:
		if n and n.has_method("to_dict"):
			data[key_of(n)] = n.call("to_dict")
	saving.emit(data)
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f == null:
		return false
	f.store_string(JSON.stringify(data, "\t"))
	saved.emit()
	return true


func has_save() -> bool:
	return FileAccess.file_exists(path)


func load_game() -> bool:
	if not has_save():
		return false
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if not parsed is Dictionary:
		return false
	var data: Dictionary = parsed
	for n in targets:
		var k := key_of(n)
		if n and data.has(k) and n.has_method("from_dict"):
			n.call("from_dict", data[k])
	loading.emit(data)
	loaded.emit()
	return true


func delete_save() -> void:
	if has_save():
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
