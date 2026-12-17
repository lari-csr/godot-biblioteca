class_name LootTable
extends Resource
## Sorteia o que um inimigo solta. Cada linha é sorteada sozinha.

@export var entries: Array[LootEntry] = []
@export var gold_min: int = 0
@export var gold_max: int = 0


## luck soma na chance (ex.: 0,1 = +10 pontos percentuais).
func roll(luck: float = 0.0) -> Array[ItemStack]:
	var out: Array[ItemStack] = []
	for e in entries:
		if e.item and randf() < e.chance + luck:
			var n := randi_range(e.min_count, e.max_count)
			if e.item.stackable:
				out.append(ItemStack.create(e.item, n))
			else:
				for i in n:
					out.append(ItemStack.create(e.item, 1))
	return out


func roll_gold() -> int:
	return randi_range(gold_min, gold_max)
