class_name Stopwatch
extends Node
## Cronômetro: conta o tempo enquanto "running". Respeita a pausa da árvore.

signal tick(elapsed: float) ## Emitido a cada frame com o tempo atual.
signal timeout ## Só no modo regressivo, quando chega a zero.

@export var autostart := true
@export var count_down := false ## true = conta para baixo a partir de start_time.
@export var start_time := 60.0 ## Usado em modo regressivo.

var elapsed := 0.0
var running := false


func _ready() -> void:
	reset()
	running = autostart


func _process(delta: float) -> void:
	if not running:
		return
	elapsed += -delta if count_down else delta
	if count_down and elapsed <= 0.0:
		elapsed = 0.0
		running = false
		timeout.emit()
	tick.emit(elapsed)


func start() -> void:
	running = true


func stop() -> void:
	running = false


func reset() -> void:
	elapsed = start_time if count_down else 0.0


## Formata como mm:ss.cc
static func format_time(seconds: float) -> String:
	var s := maxf(seconds, 0.0)
	return "%02d:%02d.%02d" % [int(s) / 60, int(s) % 60, int(fmod(s, 1.0) * 100)]
