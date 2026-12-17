class_name WaveGroup
extends Resource
## Um grupo de inimigos dentro de uma onda.

@export var enemy: EnemyData
@export var count: int = 5
## Segundos entre um inimigo e o próximo deste grupo.
@export var interval: float = 1.0
## Espera antes do primeiro inimigo do grupo (contada do início da onda).
@export var start_delay: float = 0.0
