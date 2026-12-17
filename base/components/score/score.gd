class_name Score
extends Node
## Placar: soma pontos e guarda o recorde da partida.

signal changed(score: int)

@export var start_score := 0

var score := 0:
	set(v):
		score = maxi(v, 0)
		changed.emit(score)


func _ready() -> void:
	score = start_score


func add(points: int) -> void:
	score += points


func reset() -> void:
	score = start_score
