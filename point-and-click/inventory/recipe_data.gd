class_name RecipeData
extends Resource
## Combinação: item a + item b = result (a ordem não importa).

@export var a: ItemData
@export var b: ItemData
@export var result: ItemData
@export var text: String = ""


func matches(x: ItemData, y: ItemData) -> bool:
	return (x == a and y == b) or (x == b and y == a)
