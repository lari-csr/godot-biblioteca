class_name UpgradeData
extends Resource
## Uma melhoria para escolher entre ondas.

enum Kind { DAMAGE, SPEED, MAX_HEALTH }

@export var kind: Kind = Kind.DAMAGE
@export var title: String = "Dano"
@export_multiline var description: String = "+20% de dano"
## Dano e velocidade: fração somada (0.2 = +20%). Vida: corações a mais.
@export var amount: float = 0.2
@export var color: Color = Color(1, 0.5, 0.4)
