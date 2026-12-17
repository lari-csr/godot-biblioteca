class_name Reputation
extends Node
## Reputação com a vila (−100 a 100). Muda preços e falas.

signal changed(value: int, tier: int)

enum Tier { HOSTILE, NEUTRAL, FRIENDLY, HERO }
const TIER_NAMES: Array[String] = ["Desconfiada", "Neutra", "Amigável", "Heroica"]

@export var value: int = 0
@export var hostile_below: int = -20
@export var friendly_from: int = 25
@export var hero_from: int = 60
## Multiplicador do preço de compra por nível (hostil, neutro, amigável, herói).
@export var buy_mults: Array[float] = [1.3, 1.0, 0.9, 0.8]
## Multiplicador do preço de venda por nível.
@export var sell_mults: Array[float] = [0.8, 1.0, 1.1, 1.25]


func add(n: int) -> void:
	value = clampi(value + n, -100, 100)
	changed.emit(value, tier())


func tier() -> Tier:
	if value < hostile_below:
		return Tier.HOSTILE
	if value >= hero_from:
		return Tier.HERO
	if value >= friendly_from:
		return Tier.FRIENDLY
	return Tier.NEUTRAL


func tier_name() -> String:
	return TIER_NAMES[tier()]


func buy_mult() -> float:
	return buy_mults[tier()]


func sell_mult() -> float:
	return sell_mults[tier()]


func to_dict() -> Dictionary:
	return {"value": value}


func from_dict(d: Dictionary) -> void:
	value = int(d.get("value", 0))
	changed.emit(value, tier())
