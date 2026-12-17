@tool
class_name Room
extends Node2D
## Uma sala: retângulo que prende a câmera. A fase troca de sala quando
## o jogador sai dele. O nome aparece na tela; dark escurece a sala.

@export var size: Vector2 = Vector2(640, 368):
	set(value):
		size = value
		queue_redraw()
@export var title: String = ""
@export var dark: bool = false


func _ready() -> void:
	add_to_group("rooms")


func rect() -> Rect2:
	return Rect2(global_position, size)


func _draw() -> void:
	if Engine.is_editor_hint():
		draw_rect(Rect2(Vector2.ZERO, size), Color(1, 0.8, 0.2, 0.8), false, 2.0)
