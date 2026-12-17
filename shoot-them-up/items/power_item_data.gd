class_name PowerItemData
extends Resource
## Um item que cai dos inimigos.

enum Kind {
	POWER,  ## sobe o nível do tiro
	WEAPON,  ## troca a arma (o item alterna entre as `weapons` enquanto cai)
	BOMB,  ## +1 bomba
	WINGMAN,  ## +1 ajudante
	LIFE,  ## +1 vida
	POINTS,  ## só pontos
}

@export var kind: Kind = Kind.POWER
@export var letter := "P"
@export var color := Color(1.0, 0.35, 0.3)
@export var points := 500
## Só para WEAPON: armas em que o item vai alternando.
@export var weapons: Array[ShipWeapon] = []
## Segundos em cada arma antes de trocar.
@export var cycle_time := 1.6
