@tool
extends StaticBody2D
## Plataforma retangular. Mude "size" no Inspetor e a colisão acompanha.

@export var size := Vector2(200, 32):
	set(v):
		size = v
		_update()
@export var color := Color(0.35, 0.4, 0.55):
	set(v):
		color = v
		_update()


func _ready() -> void:
	_update()


func _update() -> void:
	if not is_node_ready():
		return
	var rect: ColorRect = $ColorRect
	rect.color = color
	rect.size = size
	rect.position = -size / 2
	var shape := RectangleShape2D.new()
	shape.size = size
	$CollisionShape2D.shape = shape
