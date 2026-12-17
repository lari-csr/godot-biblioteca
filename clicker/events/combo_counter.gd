class_name ComboCounter
extends Node
## Conta cliques rápidos seguidos. Cada clique a mais aumenta o multiplicador;
## parar por mais de `window` segundos zera.
## multiplicador = 1 + min((cliques − min_clicks + 1) × bonus_per_click, max_bonus)

signal combo_changed(count: int, multiplier: float)
signal combo_ended(count: int)

## Tempo máximo entre dois cliques (segundos).
@export var window: float = 0.45
## O bônus começa a partir deste clique.
@export var min_clicks: int = 5
@export var bonus_per_click: float = 0.04
## Teto do bônus (1,5 = até ×2,5).
@export var max_bonus: float = 1.5

var count: int = 0
var time_left: float = 0.0


## Chame a cada clique. Devolve o multiplicador já com este clique.
func register() -> float:
	count += 1
	time_left = window
	combo_changed.emit(count, multiplier())
	return multiplier()


func multiplier() -> float:
	if count < min_clicks:
		return 1.0
	return 1.0 + minf((count - min_clicks + 1) * bonus_per_click, max_bonus)


## 1 logo após o clique, 0 quando vai acabar.
func progress() -> float:
	return clampf(time_left / window, 0.0, 1.0) if count > 0 else 0.0


func _process(delta: float) -> void:
	if count == 0:
		return
	time_left -= delta
	if time_left <= 0.0:
		var c := count
		count = 0
		combo_ended.emit(c)
		combo_changed.emit(0, 1.0)
