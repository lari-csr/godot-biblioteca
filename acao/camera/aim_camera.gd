class_name AimCamera
extends Camera2D
## Câmera que segue o alvo e se adianta um pouco na direção da mira.
## O alvo precisa ter aim_point (Vector2). Treme com shake().

@export var target: Node2D
## Quanto da distância até a mira a câmera anda (0.25 = um quarto).
@export_range(0.0, 1.0) var look_ahead: float = 0.25
@export var max_look_ahead: float = 70.0
## Suavidade de seguir (maior = mais rápido).
@export var follow_speed: float = 10.0
@export var shake_enabled: bool = true
## Quanto o tremor perde por segundo (px).
@export var shake_decay: float = 20.0
@export var max_shake: float = 8.0

var _shake: float = 0.0


func _ready() -> void:
	if target:
		global_position = target.global_position


func _process(delta: float) -> void:
	if not is_instance_valid(target):
		return
	var goal := target.global_position
	var aim: Variant = target.get("aim_point")
	if aim is Vector2:
		goal += ((aim as Vector2) - target.global_position).limit_length(max_look_ahead / maxf(look_ahead, 0.01)) * look_ahead
	# delta real: a câmera não para durante o hit stop.
	var real_delta := delta / maxf(Engine.time_scale, 0.001)
	global_position = global_position.lerp(goal, 1.0 - exp(-follow_speed * real_delta))
	if _shake > 0.0:
		_shake = maxf(0.0, _shake - shake_decay * real_delta)
		offset = Vector2(randf_range(-1, 1), randf_range(-1, 1)) * _shake
	else:
		offset = Vector2.ZERO


func shake(strength: float = 2.0) -> void:
	if shake_enabled:
		_shake = minf(maxf(_shake, strength), max_shake)
