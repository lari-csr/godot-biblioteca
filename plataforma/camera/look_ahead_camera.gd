class_name LookAheadCamera
extends Camera2D
## Câmera que segue o alvo, olha um pouco à frente na direção do movimento
## e respeita os limites da fase (área pintada de um TileMapLayer).

@export var target: Node2D
@export var limits_from: TileMapLayer ## Se definido, os limites viram a área usada do TileMapLayer.
@export var look_ahead_distance := 120.0 ## Quanto olha à frente, em pixels.
@export var look_ahead_speed := 2.5 ## Rapidez para virar o olhar.
@export var min_speed := 40.0 ## Velocidade horizontal mínima do alvo para virar o olhar.
@export var vertical_offset := -40.0 ## Negativo = mostra mais acima do alvo.

var _dir := 1.0
var _look := 0.0


func _ready() -> void:
	process_callback = Camera2D.CAMERA2D_PROCESS_PHYSICS
	if limits_from:
		apply_limits_from(limits_from)
	snap()


func apply_limits_from(layer: TileMapLayer) -> void:
	var used := layer.get_used_rect()
	var half := Vector2(layer.tile_set.tile_size) * 0.5
	var top_left := layer.to_global(layer.map_to_local(used.position) - half)
	var bottom_right := layer.to_global(layer.map_to_local(used.end) - half)
	limit_left = floori(top_left.x)
	limit_top = floori(top_left.y)
	limit_right = ceili(bottom_right.x)
	limit_bottom = ceili(bottom_right.y)


## Pula direto para o alvo, sem suavização.
func snap() -> void:
	if target == null:
		return
	_look = _dir * look_ahead_distance
	global_position = target.global_position + Vector2(_look, vertical_offset)
	reset_smoothing()


func _physics_process(delta: float) -> void:
	if target == null:
		return
	var body := target as CharacterBody2D
	if body and absf(body.velocity.x) > min_speed:
		_dir = signf(body.velocity.x)
	_look = lerpf(_look, _dir * look_ahead_distance, 1.0 - exp(-look_ahead_speed * delta))
	global_position = target.global_position + Vector2(_look, vertical_offset)
