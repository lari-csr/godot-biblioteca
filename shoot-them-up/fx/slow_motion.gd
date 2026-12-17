class_name SlowMotion
extends Node
## Câmera lenta curta: baixa o Engine.time_scale e volta depois (em tempo real).
## Ex.: play(0.25, 1.5) = 25% da velocidade por 1,5 s.

signal finished

var _end_ms := 0
var _active := false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS


func play(time_scale := 0.25, real_seconds := 1.2) -> void:
	Engine.time_scale = time_scale
	_end_ms = Time.get_ticks_msec() + int(real_seconds * 1000.0)
	_active = true


func is_active() -> bool:
	return _active


func stop() -> void:
	if _active:
		_active = false
		Engine.time_scale = 1.0
		finished.emit()


func _process(_delta: float) -> void:
	if _active and Time.get_ticks_msec() >= _end_ms:
		stop()


func _exit_tree() -> void:
	Engine.time_scale = 1.0
