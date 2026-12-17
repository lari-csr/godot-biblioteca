class_name ScoreBoard
extends Node
## Pontos com multiplicador que cresce enquanto o jogador não morre
## (cada inimigo e cada raspão aumentam um pouco; morrer volta para x1).
## Conta os raspões e guarda o recorde num arquivo (ConfigFile).

signal changed
signal new_record(score: int)

@export var max_multiplier := 8.0
## Quanto o multiplicador sobe por inimigo derrotado e por raspão.
@export var kill_gain := 0.05
@export var graze_gain := 0.01
## Pontos por raspão (antes do multiplicador).
@export var graze_points := 20
@export var save_path := "user://shmup_record.cfg"

var score := 0
var multiplier := 1.0
var grazes := 0
var kills := 0
var record := 0
var beat_record := false


func _ready() -> void:
	load_record()


## Soma pontos já multiplicados. Devolve quanto ganhou (para o texto na tela).
func add(points: int, use_multiplier := true) -> int:
	var gained := int(points * multiplier) if use_multiplier else points
	score += gained
	if score > record:
		if not beat_record:
			beat_record = true
			new_record.emit(score)
		record = score
	changed.emit()
	return gained


func add_kill(points: int) -> int:
	kills += 1
	var gained := add(points)
	multiplier = minf(multiplier + kill_gain, max_multiplier)
	changed.emit()
	return gained


func add_graze() -> int:
	grazes += 1
	var gained := add(graze_points)
	multiplier = minf(multiplier + graze_gain, max_multiplier)
	changed.emit()
	return gained


## Morreu: o multiplicador volta para x1.
func reset_multiplier() -> void:
	multiplier = 1.0
	changed.emit()


func load_record() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(save_path) == OK:
		record = int(cfg.get_value("score", "record", 0))


func save_record() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("score", "record", record)
	cfg.save(save_path)
