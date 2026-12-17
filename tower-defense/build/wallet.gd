class_name Wallet
extends Node
## Dinheiro do jogador.

signal changed(money: int)

@export var money: int = 200


func can_pay(amount: int) -> bool:
	return amount <= money


func pay(amount: int) -> bool:
	if not can_pay(amount):
		return false
	money -= amount
	changed.emit(money)
	return true


func add(amount: int) -> void:
	money += amount
	changed.emit(money)
