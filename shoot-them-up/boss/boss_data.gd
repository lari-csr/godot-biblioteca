class_name BossData
extends Resource
## Dados do chefe: nome e a lista de fases (a barra de vida é dividida nelas).

@export var name := "Chefe"
@export var phases: Array[BossPhase] = []
## Raio de colisão do corpo.
@export var hit_radius := 22.0
## Altura (no jogo) onde ele para depois de entrar.
@export var hover_y := 80.0
@export var enter_speed := 60.0
## Pausa sem tiros entre uma fase e outra.
@export var phase_pause := 1.2
## Pontos ao derrotar.
@export var score := 20000
