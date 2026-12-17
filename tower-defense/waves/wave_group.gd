class_name WaveGroup
extends Resource
## Um grupo dentro da onda: N inimigos iguais, um a cada X segundos.

@export var enemy: EnemyData
@export var count: int = 5
## Segundos entre um e outro.
@export var interval: float = 1.0
## Espera desde o início da onda.
@export var delay: float = 0.0
## Qual caminho (fase com caminho) ou entrada (labirinto). Usa o resto da divisão.
@export var path: int = 0


## Tempo até o último sair.
func duration() -> float:
	return delay + interval * maxf(0, count - 1)
