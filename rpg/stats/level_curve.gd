class_name LevelCurve
extends Resource
## Curva de XP: XP para passar do nível n = round(base_xp × n ^ exponent).

@export var base_xp: float = 40.0
@export var exponent: float = 1.6
@export var max_level: int = 30
## Pontos de atributo ganhos a cada nível.
@export var points_per_level: int = 3

@export_group("Valor de cada ponto")
@export var forca_per_point: float = 1.0
@export var defesa_per_point: float = 1.0
@export var agilidade_per_point: float = 1.0
@export var vida_per_point: float = 6.0
@export var mana_per_point: float = 4.0


func xp_for(level: int) -> int:
	return int(roundf(base_xp * pow(level, exponent)))


func point_value(s: StringName) -> float:
	return float(get(String(s) + "_per_point"))
