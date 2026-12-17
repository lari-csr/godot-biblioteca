class_name SkillData
extends Resource
## Uma habilidade com recarga. O que ela faz fica em quem usa (o jogador).

enum Kind { SPIN, DASH, FIREBALL }

@export var id: StringName = &""
@export var display_name: String = ""
@export var kind: Kind = Kind.SPIN
## Segundos até poder usar de novo.
@export var cooldown: float = 3.0
@export var stamina_cost: float = 20.0
@export var damage: int = 1
## Efeito aplicado (ex.: queimadura na bola de fogo).
@export var effect: StatusEffectData
@export var color: Color = Color(1, 0.9, 0.5)
