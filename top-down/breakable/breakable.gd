class_name Breakable
extends StaticBody2D
## Vaso, mato etc.: quebra com um golpe (Hurtbox filha, máscara 5 "ataque_jogador")
## e pode soltar item (LootDrop filho). Camada 1 "mundo".

signal broken

@export var piece_color: Color = Color(0.7, 0.45, 0.3)


func _ready() -> void:
	$Hurtbox.hurt.connect(func(_h: Hitbox) -> void: destroy())


func destroy() -> void:
	if is_queued_for_deletion():
		return
	Puff.spawn(get_parent(), global_position, piece_color, 7, 12)
	$LootDrop.drop(global_position, get_parent())
	broken.emit()
	queue_free()
