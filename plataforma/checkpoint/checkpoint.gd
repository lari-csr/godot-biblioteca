class_name Checkpoint
extends Area2D
## Checkpoint: quando o jogador encosta, ativa e emite "activated".
## A fase guarda o último ativado e usa respawn_position ao renascer.
## A origem é a base do mastro (chão).

signal activated(checkpoint: Checkpoint)

@export var inactive_color := Color(0.45, 0.45, 0.5)
@export var active_color := Color(0.3, 0.9, 0.4)
@export var respawn_offset := Vector2(0, -2) ## Onde o jogador reaparece, relativo à base.

var is_active := false
var respawn_position: Vector2:
	get: return global_position + respawn_offset

@onready var _flag: Polygon2D = $Flag


func _ready() -> void:
	add_to_group("checkpoint")
	_flag.color = inactive_color
	body_entered.connect(func(_b: Node2D) -> void: activate())


func activate() -> void:
	if is_active:
		return
	is_active = true
	_flag.color = active_color
	_flag.scale = Vector2(1.4, 1.4)
	create_tween().tween_property(_flag, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_BACK)
	activated.emit(self)


func deactivate() -> void:
	is_active = false
	_flag.color = inactive_color
