class_name PuzzleInfo
extends Resource
## Ficha de um minijogo para o menu: nome, cena e fases.

## Identificador para o save (não mude depois de publicar).
@export var id: String = ""
@export var title: String = ""
@export_multiline var description: String = ""
@export var color: Color = Color(0.4, 0.6, 1)
@export var scene: PackedScene
## Fases em arquivo de texto (veja LevelText).
@export_file("*.txt") var levels_file: String = ""
## Fases em Resource (vêm depois das do texto).
@export var levels: Array[PuzzleLevel] = []

var _cache: Array[PuzzleLevel] = []


func get_levels() -> Array[PuzzleLevel]:
	if _cache.is_empty():
		if levels_file != "":
			_cache.append_array(LevelText.load_file(levels_file))
		_cache.append_array(levels)
	return _cache
