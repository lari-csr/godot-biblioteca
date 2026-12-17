class_name SavedDeck
extends RefCounted
## Salva e carrega o baralho montado (caminhos dos .tres num ConfigFile).

const DEFAULT_PATH := "user://deck.cfg"


static func save(cards: Array[CardData], path: String = DEFAULT_PATH) -> Error:
	var cfg := ConfigFile.new()
	var paths := PackedStringArray()
	for c in cards:
		paths.append(c.resource_path)
	cfg.set_value("deck", "cards", paths)
	return cfg.save(path)


## Devolve o baralho salvo (vazio se não existe).
static func load_cards(path: String = DEFAULT_PATH) -> Array[CardData]:
	var out: Array[CardData] = []
	var cfg := ConfigFile.new()
	if cfg.load(path) != OK:
		return out
	for p: String in cfg.get_value("deck", "cards", PackedStringArray()):
		if ResourceLoader.exists(p):
			var c := load(p) as CardData
			if c:
				out.append(c)
	return out


static func exists(path: String = DEFAULT_PATH) -> bool:
	return FileAccess.file_exists(path)


static func delete(path: String = DEFAULT_PATH) -> void:
	if exists(path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
