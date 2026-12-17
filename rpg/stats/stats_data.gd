class_name StatsData
extends Resource
## Atributos base de um personagem ou inimigo, e quanto crescem por nível.

@export var forca: float = 5.0
@export var defesa: float = 2.0
@export var agilidade: float = 3.0
@export var vida: float = 50.0
@export var mana: float = 20.0

@export_group("Crescimento por nível")
@export var forca_growth: float = 0.0
@export var defesa_growth: float = 0.0
@export var agilidade_growth: float = 0.0
@export var vida_growth: float = 8.0
@export var mana_growth: float = 3.0


func value(s: StringName, level: int) -> float:
	return float(get(s)) + float(get(String(s) + "_growth")) * (level - 1)
