class_name Health
extends Node
## Vida: guarda os pontos e avisa (por sinais) quando muda ou acaba.

signal changed(current: int, maximum: int)
signal died

@export var max_health: int = 3

var current: int


func _ready() -> void:
	current = max_health


func damage(amount: int) -> void:
	if current <= 0 or amount <= 0:
		return
	current = maxi(0, current - amount)
	changed.emit(current, max_health)
	if current == 0:
		died.emit()


func heal(amount: int) -> void:
	if current <= 0 or amount <= 0:
		return
	current = mini(max_health, current + amount)
	changed.emit(current, max_health)


## Volta para a vida cheia (por exemplo, ao renascer).
func reset() -> void:
	current = max_health
	changed.emit(current, max_health)


func is_dead() -> bool:
	return current <= 0
