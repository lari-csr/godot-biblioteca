class_name EnemyData
extends Resource
## Tipo de inimigo: atributos, comportamento, XP e o que solta.
## XP = xp_base + xp_per_level × (nível − 1)

enum Look { SLIME, BEAST, SPIDER }

@export var id: StringName
@export var display_name: String = "Inimigo"
@export var color: Color = Color(0.4, 0.8, 0.4)
@export var look: Look = Look.SLIME
@export var size: float = 14.0
@export var stats: StatsData

@export_group("Comportamento")
@export var speed: float = 60.0
@export var aggro_radius: float = 170.0
@export var attack_range: float = 30.0
@export var attack_cooldown: float = 1.2
## Dano do ataque = força × isto.
@export var attack_mult: float = 1.0
@export var hit_status: StatusEffectData
@export_range(0.0, 1.0) var hit_status_chance: float = 0.0

@export_group("Recompensa")
@export var xp_base: int = 10
@export var xp_per_level: int = 5
@export var loot: LootTable


func xp_for(level: int) -> int:
	return xp_base + xp_per_level * (level - 1)
