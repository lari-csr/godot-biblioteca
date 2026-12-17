class_name ShakeCamera
extends Camera2D
## Câmera que segue um alvo com suavização e treme com shake().
## Uso: adicione como nó solto na fase, aponte "target" para o jogador.

@export var target: Node2D ## Quem a câmera segue.
@export var follow_speed := 8.0 ## Maior = segue mais rápido. 0 = gruda no alvo.
@export var look_ahead := Vector2(40, 0) ## Desloca a câmera na direção do movimento.
@export_group("Tremor")
@export var max_offset := Vector2(24, 16) ## Deslocamento máximo do tremor (pixels).
@export var max_roll := 0.04 ## Rotação máxima do tremor (radianos).
@export var decay := 1.8 ## Quanto o tremor diminui por segundo.
@export var noise_speed := 40.0

var _trauma := 0.0
var _time := 0.0
var _last_target_pos := Vector2.ZERO
var _noise := FastNoiseLite.new()


func _ready() -> void:
	_noise.seed = randi()
	_noise.frequency = 0.5
	ignore_rotation = false
	if target:
		global_position = target.global_position
		_last_target_pos = target.global_position
		reset_smoothing()


func _process(delta: float) -> void:
	if target:
		var vel := (target.global_position - _last_target_pos) / maxf(delta, 0.0001)
		_last_target_pos = target.global_position
		var ahead := Vector2(signf(vel.x) * look_ahead.x, signf(vel.y) * look_ahead.y) if vel.length() > 10.0 else Vector2.ZERO
		var goal := target.global_position + ahead
		if follow_speed <= 0.0:
			global_position = goal
		else:
			global_position = global_position.lerp(goal, 1.0 - exp(-follow_speed * delta))

	_time += delta
	_trauma = maxf(_trauma - decay * delta, 0.0)
	var amount := _trauma * _trauma # curva quadrática: tremor forte cai rápido
	var t := _time * noise_speed
	offset = Vector2(
		max_offset.x * amount * _noise.get_noise_2d(t, 0.0),
		max_offset.y * amount * _noise.get_noise_2d(0.0, t))
	rotation = max_roll * amount * _noise.get_noise_2d(t, t)


## Faz a câmera tremer. amount de 0.0 a 1.0 (soma com o tremor atual).
func shake(amount := 0.5) -> void:
	_trauma = clampf(_trauma + amount, 0.0, 1.0)


## Pula direto para o alvo (use depois de teleportar o jogador).
func snap_to_target() -> void:
	if target:
		global_position = target.global_position
		_last_target_pos = target.global_position
