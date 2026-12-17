class_name Projectile
extends Area2D
## Tiro em linha reta. Some ao bater na parede (máscara 1 "mundo"),
## ao acertar (Hitbox filha) ou ao levar um golpe (Hurtbox filha).

@export var speed: float = 120.0
@export var lifetime: float = 3.0
@export var puff_color: Color = Color(0.8, 0.5, 1.0)

var direction: Vector2 = Vector2.RIGHT


func _ready() -> void:
	body_entered.connect(func(_b: Node2D) -> void: _pop())
	$Hitbox.hit_landed.connect(func(_h: Area2D) -> void: _pop())
	$Hurtbox.hurt.connect(func(_h: Hitbox) -> void: _pop())


func _physics_process(delta: float) -> void:
	position += direction * speed * delta
	lifetime -= delta
	if lifetime <= 0.0:
		queue_free()


## Some com o efeito (o parry também chama).
func destroy() -> void:
	_pop()


func _pop() -> void:
	if is_queued_for_deletion():
		return
	Puff.spawn(get_parent(), global_position + Vector2(0, 4), puff_color, 5, 8)
	queue_free()
