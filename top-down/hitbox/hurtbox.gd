class_name Hurtbox
extends Area2D
## Área que recebe dano. A máscara diz de quais ataques ela apanha
## (ex.: 6 "ataque_inimigo" no jogador, 5 "ataque_jogador" nos inimigos).

signal hurt(hitbox: Hitbox)

## Enquanto true, ignora qualquer ataque (esquiva, piscando).
@export var invincible: bool = false


func _ready() -> void:
	monitorable = false


func _physics_process(_delta: float) -> void:
	if invincible:
		return
	for area in get_overlapping_areas():
		var hitbox := area as Hitbox
		if hitbox and hitbox.can_hit(self):
			hitbox.register_hit(self)
			hurt.emit(hitbox)
			if invincible or not is_inside_tree():
				return
