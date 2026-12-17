class_name SkillData
extends Resource
## Habilidade da árvore. Ativa (gasta mana, tem recarga) ou passiva (bônus fixo).

enum Kind { ACTIVE, PASSIVE }
## O que a ativa faz (quem executa é o personagem).
enum Effect { AREA, PROJECTILE, HEAL, BUFF }

@export var id: StringName
@export var display_name: String = "Habilidade"
@export_multiline var description: String = ""
@export var color: Color = Color.WHITE
@export var letter: String = "?"
@export var kind: Kind = Kind.ACTIVE
## Pontos de habilidade para liberar.
@export var cost: int = 1
@export var required_level: int = 1
## Precisa ter liberado estas antes.
@export var requires: Array[SkillData] = []
## Coluna e linha na árvore.
@export var tree_pos: Vector2i = Vector2i.ZERO

@export_group("Ativa")
@export var effect: Effect = Effect.AREA
@export var mana_cost: float = 5.0
@export var cooldown: float = 3.0
## Dano = força × power. Cura = power (fixo).
@export var power: float = 1.5
@export var radius: float = 80.0
@export var status: StatusEffectData

@export_group("Passiva")
@export var stat_mods: Dictionary[StringName, float] = {}


func is_active() -> bool:
	return kind == Kind.ACTIVE


func summary() -> String:
	if kind == Kind.PASSIVE:
		var parts: Array[String] = []
		for s in stat_mods:
			parts.append(Stat.bonus_text(s, stat_mods[s]))
		return "Passiva: " + ", ".join(parts)
	return "Ativa · %s de mana · recarga %ss" % [Stat._num(mana_cost), Stat._num(cooldown)]
