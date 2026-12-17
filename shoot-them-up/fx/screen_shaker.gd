class_name ScreenShaker
extends Node
## Tremor de tela: sacode o `target` (o Playfield) em volta da posição de descanso.
## Usa tempo real, então continua tremendo na câmera lenta.
## shake(força): força de 0 a 1, soma com o tremor atual.

@export var target: Node2D
## Deslocamento máximo em pixels.
@export var max_offset := 7.0
## Quanto o tremor some por segundo.
@export var decay := 2.2

var trauma := 0.0
var _rest := Vector2.ZERO
var _last_ms := 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_last_ms = Time.get_ticks_msec()


func shake(amount: float) -> void:
	if trauma <= 0.0 and target:
		_rest = target.position
	trauma = minf(trauma + amount, 1.0)


func _process(_delta: float) -> void:
	var now := Time.get_ticks_msec()
	var dt := (now - _last_ms) / 1000.0
	_last_ms = now
	if trauma <= 0.0 or target == null:
		return
	trauma = maxf(trauma - decay * dt, 0.0)
	var k := trauma * trauma  # quadrado: tremor forte cai rápido
	target.position = _rest + Vector2(randf_range(-1, 1), randf_range(-1, 1)) * max_offset * k
	if trauma <= 0.0:
		target.position = _rest
