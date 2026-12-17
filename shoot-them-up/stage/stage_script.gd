class_name StageScript
extends Resource
## Roteiro da fase: uma linha do tempo de formações e, no fim, o chefe.

@export var title := "Fase"
@export var events: Array[StageEvent] = []
## Quando o chefe aparece (segundos).
@export var boss_time := 50.0
@export var boss_scene: PackedScene
