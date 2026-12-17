extends Area2D
## Moeda: emite "collected" com os pontos e some.

signal collected(coin: Area2D, points: int)

@export var points := 10


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	var tw := create_tween().set_loops()
	tw.tween_property($Visual, "scale:x", 0.2, 0.4)
	tw.tween_property($Visual, "scale:x", 1.0, 0.4)


func _on_body_entered(_body: Node2D) -> void:
	collected.emit(self, points)
	set_deferred("monitoring", false)
	queue_free()
