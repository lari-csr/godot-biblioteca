class_name WaveData
extends Resource
## Uma onda: vários grupos que saem ao mesmo tempo (cada um com sua espera).

@export var groups: Array[WaveGroup] = []
## Multiplica a vida de todos os inimigos da onda.
@export var hp_mult: float = 1.0
## Dinheiro extra ao terminar de soltar a onda.
@export var clear_bonus: int = 0


func duration() -> float:
	var d := 0.0
	for g in groups:
		d = maxf(d, g.duration())
	return d


## Quantos de cada inimigo: [[EnemyData, total], ...] na ordem em que aparecem.
func summary() -> Array:
	var out: Array = []
	for g in groups:
		var found := false
		for row: Array in out:
			if row[0] == g.enemy:
				row[1] += g.count
				found = true
		if not found:
			out.append([g.enemy, g.count])
	return out
