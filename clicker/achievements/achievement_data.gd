class_name AchievementData
extends Resource
## Uma conquista: libera quando o valor de `kind` chega em `value`.

enum Kind {
	CLICKS,           ## cliques (sempre)
	LIFETIME_EARNED,  ## pontos ganhos (sempre)
	PPS,              ## produção por segundo atual
	GENERATOR_OWNED,  ## unidades de `generator`
	TOTAL_OWNED,      ## unidades de todos os geradores
	UPGRADES,         ## melhorias compradas nesta rodada
	PRESTIGES,        ## vezes que recomeçou
	COMBO,            ## maior combo
	BONUSES,          ## bônus clicados
	PLAY_TIME,        ## segundos jogados
}

@export var id: StringName
@export var display_name: String = "Conquista"
@export var description: String = ""
@export var kind: Kind = Kind.CLICKS
@export var value: float = 1.0
@export var generator: GeneratorData
@export var color: Color = Color.GOLD
