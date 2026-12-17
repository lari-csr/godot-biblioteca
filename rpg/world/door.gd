class_name Door
extends Area2D
## Porta: quando o jogador encosta, emite `used`. Quem usa decide a transição
## (escurecer, mover o jogador para `destination`, ajustar a câmera).

signal used(door: Door, body: Node2D)

## Para onde o jogador vai.
@export var destination: Vector2
@export var label: String = ""
@export var size: Vector2 = Vector2(56, 14)
@export var player_group: StringName = &"player"
## Desenha um tapete com o texto (portas de dentro).
@export var show_mat: bool = false


func _ready() -> void:
	collision_layer = 0
	collision_mask = 1 << 1  # camada 2: jogador
	var shape := CollisionShape2D.new()
	var r := RectangleShape2D.new()
	r.size = size
	shape.shape = r
	add_child(shape)
	body_entered.connect(func(b: Node2D) -> void:
		if b.is_in_group(player_group):
			used.emit(self, b))


func _draw() -> void:
	if not show_mat:
		return
	draw_rect(Rect2(-size / 2.0 - Vector2(0, 6), size + Vector2(0, 6)), Color(0.55, 0.25, 0.2))
	var f := ThemeDB.fallback_font
	draw_string(f, Vector2(-size.x / 2.0, 4), label, HORIZONTAL_ALIGNMENT_CENTER, size.x, 12, Color(1, 1, 1, 0.8))
