class_name ItemData
extends Resource
## Dados de um item que dá para pegar (moeda, coração, chave).

enum Kind { COIN, HEART, KEY }

@export var kind: Kind = Kind.COIN
@export var display_name: String = ""
@export var amount: int = 1
@export var color: Color = Color.WHITE
