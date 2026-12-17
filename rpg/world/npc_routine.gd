class_name NpcRoutine
extends Node
## Leva o `body` até o lugar da rotina conforme a hora do GameClock.
## Lugares dentro de casas: sai pela porta, anda até a entrada do destino e aparece dentro.

signal arrived(step: RoutineStep)
signal moving(step: RoutineStep)

@export var body: Node2D
@export var clock: GameClock
@export var steps: Array[RoutineStep] = []
@export var speed: float = 70.0

var current: RoutineStep
var walking: bool = false
## Fila de ações: [["walk" ou "jump", posição]]
var _queue: Array = []


func _ready() -> void:
	if clock:
		clock.hour_changed.connect(func(_h: int) -> void: _update(false))
	_update.call_deferred(true)


## Passo valendo agora: o de maior hora ≤ hora atual (ou o último, virando a noite).
func step_for(h: int) -> RoutineStep:
	var best: RoutineStep = null
	var latest: RoutineStep = null
	for s in steps:
		if latest == null or s.hour > latest.hour:
			latest = s
		if s.hour <= h and (best == null or s.hour > best.hour):
			best = s
	return best if best else latest


func _update(snap: bool) -> void:
	if clock == null or steps.is_empty():
		return
	var s := step_for(clock.hour())
	if s == current and not snap:
		return
	var prev := current
	current = s
	_queue.clear()
	if snap:
		body.position = s.position
		walking = false
		return
	if prev and prev.entrance != Vector2.ZERO and prev.entrance != s.entrance:
		_queue.append(["jump", prev.entrance])  # sai pela porta
	if s.entrance != Vector2.ZERO:
		if prev == null or prev.entrance != s.entrance:
			_queue.append(["walk", s.entrance])
			_queue.append(["jump", s.position])
		else:
			_queue.append(["walk", s.position])  # mesmo interior
	else:
		_queue.append(["walk", s.position])
	walking = true
	moving.emit(s)


## Vai direto para o lugar certo (ao carregar o jogo).
func snap() -> void:
	_update(true)


func _physics_process(delta: float) -> void:
	if _queue.is_empty():
		if walking:
			walking = false
			arrived.emit(current)
		return
	var a: Array = _queue[0]
	var target: Vector2 = a[1]
	if a[0] == "jump":
		body.position = target
		_queue.pop_front()
		return
	var to := target - body.position
	var stepv := speed * delta
	if to.length() <= stepv:
		body.position = target
		_queue.pop_front()
	else:
		body.position += to.normalized() * stepv
