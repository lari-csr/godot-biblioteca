extends Node
## Autoload "Save": salva/carrega o jogo (um Dictionary) e guarda recordes.
## Usa store_var/get_var sem objetos, então o arquivo não executa código.

const SAVE_PATH := "user://save.dat"
const RECORDS_PATH := "user://records.cfg"

## Marcado pelo menu antes de abrir a fase: a fase lê e aplica o save no _ready.
var load_requested := false


func has_save() -> bool:
	return FileAccess.file_exists(SAVE_PATH)


func save_game(data: Dictionary) -> void:
	var f := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f == null:
		push_error("Não foi possível salvar: %s" % FileAccess.get_open_error())
		return
	f.store_var(data)


func load_game() -> Dictionary:
	if not has_save():
		return {}
	var f := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if f == null:
		return {}
	var data: Variant = f.get_var(false)
	return data if data is Dictionary else {}


func delete_save() -> void:
	if has_save():
		DirAccess.remove_absolute(SAVE_PATH)


## Devolve true uma única vez depois que alguém pediu para carregar.
func consume_load_request() -> bool:
	var r := load_requested
	load_requested = false
	return r


func get_record(key: String, default: Variant = null) -> Variant:
	var cfg := ConfigFile.new()
	cfg.load(RECORDS_PATH)
	return cfg.get_value("records", key, default)


func set_record(key: String, value: Variant) -> void:
	var cfg := ConfigFile.new()
	cfg.load(RECORDS_PATH)
	cfg.set_value("records", key, value)
	cfg.save(RECORDS_PATH)
