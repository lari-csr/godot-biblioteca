class_name CardLibrary
extends Resource
## Lista de todas as cartas que existem (coleção, debug de comprar qualquer carta).

@export var cards: Array[CardData] = []


func find(id: StringName) -> CardData:
	for c in cards:
		if c.id == id:
			return c
	return null
