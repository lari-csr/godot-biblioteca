class_name Pickup
extends Area2D
## Item no chão. Quem encosta e tem collect(item) -> bool pega o item.
## Máscara: 2 "jogador".

@export var item: ItemData:
	set(value):
		item = value
		if is_node_ready():
			$Icon.item = value
## Tempo antes de poder pegar (para o item "pular" ao cair).
@export var delay: float = 0.0

var _time: float = 0.0


func _ready() -> void:
	$Icon.item = item
	body_entered.connect(_on_body_entered)
	_time = randf() * TAU


## Animação de "saltar" do inimigo ou do vaso.
func pop() -> void:
	delay = 0.35
	var icon: Node2D = $Icon
	icon.scale = Vector2.ZERO
	var tw := create_tween()
	tw.tween_property(icon, "scale", Vector2.ONE, 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(icon, "position:y", -10.0, 0.15).set_ease(Tween.EASE_OUT)
	tw.tween_property(icon, "position:y", -4.0, 0.15).set_ease(Tween.EASE_IN)


func _physics_process(delta: float) -> void:
	_time += delta
	if delay > 0.0:
		delay -= delta
		if delay <= 0.0:
			for body in get_overlapping_bodies():
				_on_body_entered(body)
		return
	$Icon.position.y = -4.0 + roundf(sin(_time * 4.0) * 1.5)


func _on_body_entered(body: Node2D) -> void:
	if delay > 0.0 or not item or is_queued_for_deletion():
		return
	if body.has_method("collect") and body.collect(item):
		queue_free()
