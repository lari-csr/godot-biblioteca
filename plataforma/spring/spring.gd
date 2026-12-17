extends Area2D
## Mola: joga para cima quem tem o método bounce(força) e não está subindo.
## A origem é a base (chão).

signal bounced(body: Node2D)

@export var strength := 1200.0 ## Velocidade para cima, em pixels/s.

@onready var _top: Node2D = $Top


func _ready() -> void:
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node2D) -> void:
	if not body.has_method("bounce"):
		return
	if body is CharacterBody2D and (body as CharacterBody2D).velocity.y < 0.0:
		return
	body.call("bounce", strength)
	var tw := create_tween()
	_top.scale.y = 0.4
	tw.tween_property(_top, "scale:y", 1.0, 0.35).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
	bounced.emit(body)
