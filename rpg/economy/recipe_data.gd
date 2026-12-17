class_name RecipeData
extends Resource
## Receita: ingredientes (+ dinheiro) viram um item.

@export var result: ItemData
@export var result_count: int = 1
@export var ingredients: Array[ItemAmount] = []
@export var gold_cost: int = 0
