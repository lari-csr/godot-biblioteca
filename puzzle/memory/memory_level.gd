class_name MemoryLevel
extends PuzzleLevel
## Fase da Memória: tamanho da grade e as cartas que podem aparecer.

@export var columns: int = 4
@export var rows: int = 3
## Cartas usadas (a fase pega as primeiras colunas*linhas/2).
@export var cards: Array[CardData] = []
## Mostra todas as cartas por um instante no começo (0 = não mostra).
@export var peek_time: float = 0.0
