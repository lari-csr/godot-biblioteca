class_name BonusKind
extends Resource
## Tipo de bônus que aparece na tela. Ao ser clicado, multiplica a produção
## e/ou o clique por `duration` segundos, ou dá pontos na hora.

@export var id: StringName
@export var title: String = "Bônus"
@export var color: Color = Color.GOLD
## Chance relativa de sair (peso).
@export var weight: float = 1.0
@export var prod_mult: float = 1.0
@export var click_mult: float = 1.0
@export var duration: float = 20.0
## Se > 0: dá na hora este tanto de segundos de produção (sem multiplicador).
@export var instant_seconds: float = 0.0
## Mínimo de pontos do ganho instantâneo (vale no começo, sem produção).
@export var instant_min: float = 50.0


func describe() -> String:
	if instant_seconds > 0.0:
		return "%s! +%s de produção" % [title, NumberFormat.time(instant_seconds)]
	var parts: Array[String] = []
	if prod_mult != 1.0:
		parts.append("produção ×%s" % NumberFormat.small(prod_mult, 1))
	if click_mult != 1.0:
		parts.append("clique ×%s" % NumberFormat.small(click_mult, 1))
	return "%s! %s por %ds" % [title, ", ".join(parts), int(duration)]
