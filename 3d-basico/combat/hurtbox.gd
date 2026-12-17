class_name Hurtbox
extends Area3D
## Área que recebe golpes de Hitbox e repassa o dano para um Health.

signal hurt(amount: int, hitbox: Hitbox)

@export var health: Health


func receive(hit: Hitbox) -> void:
	if health == null or health.take_damage(hit.damage, hit):
		hurt.emit(hit.damage, hit)
