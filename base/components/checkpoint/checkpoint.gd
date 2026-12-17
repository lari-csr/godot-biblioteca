class_name Checkpoint
extends Area2D
## Checkpoint: quando o corpo entra, ativa e emite "activated".
## A fase guarda o último ativado e usa respawn_position ao renascer.

signal activated(checkpoint: Checkpoint)

@export var inactive_color := Color(0.45, 0.45, 0.5)
@export var active_color := Color(0.3, 0.9, 0.4)
@export var respawn_offset := Vector2(0, -24) ## Onde o jogador reaparece, relativo ao checkpoint.

@onready var _flag: Polygon2D = $Flag

var is_active := false
var respawn_position: Vector2:
	get: return global_position + respawn_offset


func _ready() -> void:
	_flag.color = inactive_color
	body_entered.connect(func(_b: Node2D) -> void: activate())


## silent = true não emite o sinal (usado ao carregar um save).
func activate(silent := false) -> void:
	if is_active:
		return
	is_active = true
	_flag.color = active_color
	if not silent:
		var tw := create_tween()
		_flag.scale = Vector2(1.4, 1.4)
		tw.tween_property(_flag, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_BACK)
		activated.emit(self)


func deactivate() -> void:
	is_active = false
	_flag.color = inactive_color
