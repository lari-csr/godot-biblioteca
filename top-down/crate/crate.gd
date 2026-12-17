class_name Crate
extends CharacterBody2D
## Caixa que anda um tile por empurrão (o jogador chama push).
## Camada 4 "caixa"; bloqueia com 1 "mundo", 3 "inimigo" e 4 "caixa".

signal moved

@export var tile_size: int = 16
@export var move_time: float = 0.18

var _moving: bool = false


func push(dir: Vector2) -> bool:
	if _moving:
		return false
	var motion := dir * tile_size
	if test_move(global_transform, motion):
		return false
	_moving = true
	var tw := create_tween()
	tw.tween_property(self, "position", position + motion, move_time)
	tw.tween_callback(func() -> void:
		_moving = false
		moved.emit())
	return true
