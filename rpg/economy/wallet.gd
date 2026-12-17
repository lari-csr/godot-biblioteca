class_name Wallet
extends Node
## Dinheiro do personagem.

signal changed(gold: int)

@export var gold: int = 0


func add(n: int) -> void:
	gold += n
	changed.emit(gold)


func can_pay(n: int) -> bool:
	return gold >= n


func spend(n: int) -> bool:
	if gold < n:
		return false
	gold -= n
	changed.emit(gold)
	return true


func to_dict() -> Dictionary:
	return {"gold": gold}


func from_dict(d: Dictionary) -> void:
	gold = int(d.get("gold", 0))
	changed.emit(gold)
