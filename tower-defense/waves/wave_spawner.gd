class_name WaveSpawner
extends Node
## Solta as ondas. Não cria inimigos: avisa spawn_requested e quem ouve cria.
## A 1ª onda espera o jogador. Depois, conta um tempo até a próxima.
## Chamar mais cedo dá bônus pelo tempo que faltava.

signal spawn_requested(enemy: EnemyData, path: int, hp_mult: float)
signal wave_started(index: int)
## Terminou de soltar a onda (ainda pode ter inimigos vivos).
signal wave_spawned(index: int)
signal all_spawned
## Bônus por chamar cedo.
signal called_early(bonus: int)

@export var waves: Array[WaveData] = []
## Segundos entre o fim de uma onda e o início da próxima.
@export var time_between: float = 15.0
## Dinheiro por segundo adiantado.
@export var early_bonus_per_second: float = 2.0

## Índice da onda atual (-1 = nenhuma começou).
var current := -1
## Contagem até a próxima onda (-1 = esperando o jogador ou acabou).
var countdown := -1.0
var _active: Array = []   # [grupo, tempo até o próximo, quantos faltam]
var _spawning := false


func total() -> int:
	return waves.size()


func next_wave() -> WaveData:
	return waves[current + 1] if current + 1 < waves.size() else null


func is_spawning() -> bool:
	return _spawning


func finished() -> bool:
	return current >= waves.size() - 1 and not _spawning


## Pode chamar a próxima agora (antes da 1ª, ou durante a contagem).
func can_call() -> bool:
	return next_wave() != null and not _spawning


## Bônus se chamar agora.
func early_bonus() -> int:
	return int(countdown * early_bonus_per_second) if countdown > 0.0 else 0


## Chama a próxima onda. Retorna o bônus dado.
func call_next() -> int:
	if not can_call():
		return 0
	var bonus := early_bonus()
	if bonus > 0:
		called_early.emit(bonus)
	_start(current + 1)
	return bonus


## Debug: solta a onda atual inteira e pula para a próxima.
func skip() -> void:
	if _spawning:
		_spawning = false
		_active.clear()
		_finish_wave()
	elif can_call():
		_start(current + 1)


func _start(i: int) -> void:
	current = i
	countdown = -1.0
	_spawning = true
	_active.clear()
	for g in waves[i].groups:
		_active.append([g, g.delay, g.count])
	wave_started.emit(i)


func _process(delta: float) -> void:
	if _spawning:
		_tick(delta)
	elif countdown > 0.0:
		countdown -= delta
		if countdown <= 0.0:
			countdown = -1.0
			_start(current + 1)


func _tick(delta: float) -> void:
	var w := waves[current]
	var any := false
	for a: Array in _active:
		if a[2] <= 0:
			continue
		any = true
		a[1] -= delta
		while a[1] <= 0.0 and a[2] > 0:
			var g: WaveGroup = a[0]
			spawn_requested.emit(g.enemy, g.path, w.hp_mult)
			a[2] -= 1
			a[1] += g.interval
	if not any:
		_spawning = false
		_finish_wave()


func _finish_wave() -> void:
	wave_spawned.emit(current)
	if current + 1 < waves.size():
		countdown = time_between
	else:
		all_spawned.emit()
