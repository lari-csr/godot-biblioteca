class_name LootEntry
extends Resource
## Linha da tabela de chances: item, chance (0 a 1) e quantidade.

@export var item: ItemData
@export_range(0.0, 1.0) var chance: float = 0.5
@export var min_count: int = 1
@export var max_count: int = 1
