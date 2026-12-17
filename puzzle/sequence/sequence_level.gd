class_name SequenceLevel
extends PuzzleLevel
## Fase da Sequência: botões (cor e nota) e quantas rodadas vencer.

## Cor de cada botão (a quantidade de cores é a quantidade de botões).
@export var colors: PackedColorArray = PackedColorArray([Color(0.9, 0.25, 0.25), Color(0.25, 0.75, 0.3), Color(0.25, 0.45, 0.95), Color(0.95, 0.8, 0.2)])
## Nota (Hz) de cada botão.
@export var notes: PackedFloat32Array = PackedFloat32Array([330.0, 392.0, 494.0, 587.0])
## Colunas da grade de botões.
@export var columns: int = 2
@export var rounds: int = 6
## Tempo de cada passo na primeira rodada.
@export var start_interval: float = 0.6
## Quanto o passo encurta a cada rodada.
@export var speed_up: float = 0.04
@export var min_interval: float = 0.22
