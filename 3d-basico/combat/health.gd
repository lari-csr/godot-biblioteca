class_name Health
extends Node
## Vida reaproveitável. Dano, cura, invencibilidade curta e morte por sinais.

signal changed(current: int, maximum: int)
signal damaged(amount: int, source: Node)
signal died

@export var max_health := 5
@export var invulnerable_time := 0.4  ## segundos sem levar dano depois de um golpe

var current := 0
var _safe_until := 0


func _ready() -> void:
	current = max_health


## Devolve true se o dano entrou.
func take_damage(amount: int, source: Node = null) -> bool:
	if amount <= 0 or current <= 0 or Time.get_ticks_msec() < _safe_until:
		return false
	current = maxi(current - amount, 0)
	_safe_until = Time.get_ticks_msec() + int(invulnerable_time * 1000.0)
	damaged.emit(amount, source)
	changed.emit(current, max_health)
	if current == 0:
		died.emit()
	return true


func heal(amount: int) -> void:
	if current <= 0:
		return
	current = mini(current + amount, max_health)
	changed.emit(current, max_health)


func reset() -> void:
	current = max_health
	_safe_until = 0
	changed.emit(current, max_health)


func is_dead() -> bool:
	return current <= 0


## Para carregar um save: põe a vida direto, sem sinais de dano.
func set_current(value: int) -> void:
	current = clampi(value, 0, max_health)
	changed.emit(current, max_health)
