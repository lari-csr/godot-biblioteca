class_name StageEvent
extends Resource
## Uma entrada na linha do tempo da fase: quando e onde uma formação entra.

## Segundos desde o começo da fase.
@export var time := 0.0
@export var formation: Formation
## Onde entra, de um lado ao outro da tela (0 = esquerda, 1 = direita, no jogo).
@export_range(0.0, 1.0) var across := 0.5
## Espelha o caminho (a mesma curva vindo do outro lado).
@export var mirror := false
## Item que o ÚLTIMO da formação solta (sobrescreve o do inimigo).
@export var drop: PowerItemData
