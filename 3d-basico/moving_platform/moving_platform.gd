class_name MovingPlatform
extends AnimatableBody3D
## Vai e volta entre a posição inicial e `offset`. Quem está em cima vai junto
## (o CharacterBody3D herda a velocidade do chão sozinho).

@export var offset := Vector3(0, 4, 0)
@export var duration := 3.0
@export var wait := 1.0
@export var start_delay := 0.0
@export var active := true: set = set_active

var _tween: Tween


func _ready() -> void:
	sync_to_physics = true
	var start := position
	_tween = create_tween().set_loops().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	_tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_tween.tween_interval(start_delay + 0.001)
	_tween.tween_property(self, "position", start + offset, duration)
	_tween.tween_interval(wait)
	_tween.tween_property(self, "position", start, duration)
	_tween.tween_interval(maxf(wait - start_delay, 0.001))
	set_active(active)


func set_active(value: bool) -> void:
	active = value
	if _tween:
		if value:
			_tween.play()
		else:
			_tween.pause()
