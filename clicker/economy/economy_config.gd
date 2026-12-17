class_name EconomyConfig
extends Resource
## Todas as listas e números de equilíbrio num lugar só. Fórmulas no README.

@export var currency_name: String = "cristais"
@export var generators: Array[GeneratorData] = []
@export var upgrades: Array[UpgradeData] = []
## Pontos por clique antes das melhorias.
@export var click_base: float = 1.0
## O gerador aparece quando os pontos da rodada chegam a base_cost × isto.
@export var reveal_fraction: float = 0.5

@export_group("Prestígio")
@export var prestige_name: String = "essência"
## Ganho total = floor(prestige_scale × (pontos de sempre / prestige_base) ^ prestige_exponent)
@export var prestige_base: float = 1e6
@export var prestige_exponent: float = 0.5
@export var prestige_scale: float = 1.0
## Bônus de cada ponto de prestígio (0,1 = +10% em tudo).
@export var prestige_bonus: float = 0.1

@export_group("Offline")
## Fração da produção ganha com o jogo fechado (0,5 = metade).
@export var offline_efficiency: float = 0.5
@export var offline_max_hours: float = 8.0
## Abaixo disso não mostra a tela "enquanto você estava fora".
@export var offline_min_seconds: float = 60.0

@export_group("Conquistas")
## Bônus de cada conquista (0,02 = +2% em tudo).
@export var achievement_bonus: float = 0.02
