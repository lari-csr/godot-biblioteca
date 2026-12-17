class_name WaveSet
extends Resource
## Lista de ondas e como a dificuldade sobe. Depois da última onda,
## ela se repete, cada vez mais difícil.

@export var waves: Array[WaveData] = []

@export_group("Dificuldade por onda")
## Vida a mais por onda (0.12 = +12% a cada onda).
@export var health_growth: float = 0.12
@export var speed_growth: float = 0.03
## Inimigos a mais por onda.
@export var count_growth: float = 0.08
@export var max_speed_mult: float = 1.6


func wave(n: int) -> WaveData:
	return waves[clampi(n - 1, 0, waves.size() - 1)]


func health_mult(n: int) -> float:
	return 1.0 + health_growth * (n - 1)


func speed_mult(n: int) -> float:
	return minf(1.0 + speed_growth * (n - 1), max_speed_mult)


func count_mult(n: int) -> float:
	return 1.0 + count_growth * (n - 1)
