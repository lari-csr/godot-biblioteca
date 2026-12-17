class_name PickupData
extends Resource
## Dados de algo que se pega no chão: moeda, cura ou power-up temporário.

enum Kind { COIN, HEAL, SPEED, TRIPLE }

@export var kind: Kind = Kind.COIN
@export var display_name: String = "Moeda"
@export var amount: int = 1
## Duração do power-up, em segundos.
@export var duration: float = 8.0
@export var color: Color = Color(1, 0.85, 0.3)
## Puxado quando o jogador chega perto (moedas).
@export var magnet: bool = true
## Some sozinho depois disso (0 = nunca).
@export var lifetime: float = 12.0
