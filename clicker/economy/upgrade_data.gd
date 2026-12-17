class_name UpgradeData
extends Resource
## Melhoria comprada uma vez. Aparece quando o marco (unlock) é atingido.

enum Effect {
	CLICK_MULT,      ## clique × value
	GENERATOR_MULT,  ## produção de `generator` × value
	ALL_MULT,        ## toda a produção × value
	CLICK_FROM_PPS,  ## clique ganha value × produção por segundo (0,01 = 1%)
}

enum Unlock {
	ALWAYS,           ## sempre visível
	GENERATOR_OWNED,  ## ter unlock_value unidades de `generator`
	RUN_EARNED,       ## ter ganho unlock_value pontos nesta rodada
	CLICKS,           ## ter clicado unlock_value vezes nesta rodada
}

@export var id: StringName
@export var display_name: String = "Melhoria"
@export var color: Color = Color.GOLD
@export var cost: float = 100.0
@export var effect: Effect = Effect.CLICK_MULT
@export var value: float = 2.0
## Usado por GENERATOR_MULT e GENERATOR_OWNED.
@export var generator: GeneratorData
@export var unlock: Unlock = Unlock.ALWAYS
@export var unlock_value: float = 0.0


## Texto curto do efeito, ex.: "Picareta: produção ×2".
func describe() -> String:
	var v := NumberFormat.small(value, 2)
	match effect:
		Effect.CLICK_MULT:
			return "Clique ×%s" % v
		Effect.GENERATOR_MULT:
			return "%s: produção ×%s" % [generator.display_name if generator else "?", v]
		Effect.ALL_MULT:
			return "Toda a produção ×%s" % v
		Effect.CLICK_FROM_PPS:
			return "Clique ganha +%s%% da produção/s" % NumberFormat.small(value * 100.0, 1)
	return ""
