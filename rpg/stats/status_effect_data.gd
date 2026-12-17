class_name StatusEffectData
extends Resource
## Efeito de status (veneno, queimadura, lentidão, força temporária...).

@export var id: StringName
@export var display_name: String = "Efeito"
@export var color: Color = Color.WHITE
## Letra mostrada no ícone.
@export var letter: String = "?"
@export var duration: float = 6.0
@export var is_debuff: bool = true

@export_group("Dano por tempo")
@export var damage_per_tick: float = 0.0
@export var tick_interval: float = 1.0

@export_group("Modificadores")
## 0,5 = metade da velocidade.
@export var speed_mult: float = 1.0
## Ex.: {"forca": 5}
@export var stat_mods: Dictionary[StringName, float] = {}


func describe() -> String:
	var parts: Array[String] = []
	if damage_per_tick > 0.0:
		parts.append("%s de dano a cada %ss" % [Stat._num(damage_per_tick), Stat._num(tick_interval)])
	if speed_mult != 1.0:
		parts.append("velocidade ×%s" % Stat._num(speed_mult))
	for s in stat_mods:
		parts.append(Stat.bonus_text(s, stat_mods[s]))
	return ", ".join(parts)
