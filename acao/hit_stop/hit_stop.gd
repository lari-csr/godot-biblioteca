class_name HitStop
extends Node
## Congela o jogo por um instante (Engine.time_scale) para dar peso aos golpes.

@export var enabled: bool = true
## Velocidade do jogo durante a parada (0.0 = parado).
@export_range(0.0, 1.0) var slow_scale: float = 0.05
## Tempo mínimo entre duas paradas (armas rápidas não travam o jogo todo).
@export var min_interval: float = 0.12

var _count: int = 0
var _last_msec: int = -100000


## force: ignora o intervalo mínimo (morte, dano no jogador).
func stop(duration: float = 0.05, force: bool = false) -> void:
	if not enabled or duration <= 0.0:
		return
	var now := Time.get_ticks_msec()
	if not force and now - _last_msec < int(min_interval * 1000.0):
		return
	_last_msec = now
	Engine.time_scale = slow_scale
	_count += 1
	var mine := _count
	# Timer que ignora o time_scale (último argumento).
	await get_tree().create_timer(duration, true, false, true).timeout
	# Só a última parada pedida volta a velocidade ao normal.
	if mine == _count:
		Engine.time_scale = 1.0


func _exit_tree() -> void:
	Engine.time_scale = 1.0
