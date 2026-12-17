class_name WorldState
extends RefCounted
## Estado do mundo: variáveis de progresso, inventário, diário e sala atual.
## Salva num arquivo (ConfigFile). Avisa por sinais quando muda.

signal flags_changed
signal inventory_changed
signal journal_changed

## Variáveis ligadas (chave = nome; valor sempre true).
var flags: Dictionary = {}
var items: Array[ItemData] = []
var journal: PackedStringArray = PackedStringArray()
var room: String = ""
var entry: String = ""
var path: String = "user://adventure.cfg"


func has_flag(f: String) -> bool:
	return flags.has(f)


func set_flag(f: String, on: bool = true) -> void:
	if on == flags.has(f):
		return
	if on:
		flags[f] = true
	else:
		flags.erase(f)
	flags_changed.emit()


func has_item(it: ItemData) -> bool:
	return it in items


func add_item(it: ItemData) -> void:
	if it and not it in items:
		items.append(it)
		inventory_changed.emit()


func remove_item(it: ItemData) -> void:
	if it in items:
		items.erase(it)
		inventory_changed.emit()


## Devolve true se a pista é nova.
func add_clue(text: String) -> bool:
	if text == "" or text in journal:
		return false
	journal.append(text)
	journal_changed.emit()
	return true


func save() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("world", "flags", flags.keys())
	var paths := PackedStringArray()
	for it in items:
		paths.append(it.resource_path)
	cfg.set_value("world", "items", paths)
	cfg.set_value("world", "journal", journal)
	cfg.set_value("world", "room", room)
	cfg.set_value("world", "entry", entry)
	cfg.save(path)


## Devolve false se não tem save.
func load_save() -> bool:
	var cfg := ConfigFile.new()
	if cfg.load(path) != OK:
		return false
	flags.clear()
	for f in cfg.get_value("world", "flags", []):
		flags[str(f)] = true
	items.clear()
	for p in cfg.get_value("world", "items", PackedStringArray()):
		var it := load(p) as ItemData
		if it:
			items.append(it)
	journal = cfg.get_value("world", "journal", PackedStringArray())
	room = cfg.get_value("world", "room", "")
	entry = cfg.get_value("world", "entry", "")
	flags_changed.emit()
	inventory_changed.emit()
	journal_changed.emit()
	return true


func has_save() -> bool:
	return FileAccess.file_exists(path)


func delete_save() -> void:
	if has_save():
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
