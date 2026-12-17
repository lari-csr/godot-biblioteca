class_name RoomCamera
extends Camera2D
## Câmera que segue o alvo sem sair da sala atual, desliza na troca de sala
## e treme com shake().

@export var target: Node2D
@export var transition_time: float = 0.45
@export var shake_enabled: bool = true
## Quanto o tremor perde por segundo (px).
@export var shake_decay: float = 18.0

var room_rect: Rect2 = Rect2(-1e6, -1e6, 2e6, 2e6)
var _shake: float = 0.0
var _moving: bool = false


func _process(delta: float) -> void:
	if target and not _moving:
		global_position = clamp_to_room(target.global_position)
	if _shake > 0.0:
		_shake = maxf(0.0, _shake - shake_decay * delta)
		offset = Vector2(randf_range(-1, 1), randf_range(-1, 1)) * _shake
	else:
		offset = Vector2.ZERO


## Posição da câmera mais perto de p sem mostrar fora da sala.
func clamp_to_room(p: Vector2) -> Vector2:
	var half := get_viewport_rect().size * 0.5 / zoom
	var r := room_rect
	var out := p
	for axis in 2:
		if r.size[axis] <= half[axis] * 2.0:
			out[axis] = r.get_center()[axis]
		else:
			out[axis] = clampf(p[axis], r.position[axis] + half[axis], r.end[axis] - half[axis])
	return out


## Troca de sala na hora (início da fase).
func snap_to_room(rect: Rect2) -> void:
	room_rect = rect
	if target:
		global_position = clamp_to_room(target.global_position)
	reset_smoothing()


## Desliza até a sala nova; roda mesmo com o jogo pausado.
func move_to_room(rect: Rect2, focus: Vector2) -> void:
	room_rect = rect
	_moving = true
	var tw := create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tw.tween_property(self, "global_position", clamp_to_room(focus), transition_time) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await tw.finished
	_moving = false


func shake(strength: float = 3.0) -> void:
	if shake_enabled:
		_shake = maxf(_shake, strength)
