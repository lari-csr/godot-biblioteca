class_name BossPhase
extends Resource
## Uma fase do chefe: um pedaço da barra de vida com padrões próprios.

@export var name := "Fase"
@export var hp := 250
## Segundos para vencer a fase. Acabou o tempo: passa para a próxima sem bônus.
@export var time_limit := 25.0
## Padrões do corpo nesta fase (todos ao mesmo tempo).
@export var patterns: Array[BulletPattern] = []
## Bônus por vencer antes do tempo (mais os segundos que sobraram × time_bonus).
@export var bonus := 5000
@export var time_bonus := 200
## Balanço de um lado para o outro.
@export var sway_amplitude := 60.0
@export var sway_speed := 0.8
## As partes atiram mais rápido nesta fase (1 = normal).
@export var parts_rate := 1.0
