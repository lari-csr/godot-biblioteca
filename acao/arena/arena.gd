@tool
class_name Arena
extends Node2D
## Arena retangular com paredes em volta e pilares. Desenha o chão e cria
## as colisões (camada 1 "mundo") a partir dos valores exportados.

@export var size: Vector2 = Vector2(960, 640):
	set(value):
		size = value
		_rebuild()
@export var wall: float = 16.0:
	set(value):
		wall = value
		_rebuild()
## Pilares (retângulos em coordenadas da arena).
@export var pillars: Array[Rect2] = []:
	set(value):
		pillars = value
		_rebuild()
@export var floor_color: Color = Color(0.16, 0.17, 0.22)
@export var grid_color: Color = Color(0.2, 0.21, 0.27)
@export var wall_color: Color = Color(0.36, 0.34, 0.42)

var _body: StaticBody2D


func _ready() -> void:
	z_index = -10
	_rebuild()


## Área andável (dentro das paredes), em coordenadas globais.
func inner_rect() -> Rect2:
	return Rect2(global_position + Vector2(wall, wall), size - Vector2(wall, wall) * 2.0)


func _rebuild() -> void:
	if not is_inside_tree():
		return
	queue_redraw()
	if _body:
		_body.queue_free()
	_body = StaticBody2D.new()
	_body.collision_layer = 1
	_body.collision_mask = 0
	add_child(_body)
	for r in _solid_rects():
		var shape := RectangleShape2D.new()
		shape.size = r.size
		var col := CollisionShape2D.new()
		col.shape = shape
		col.position = r.get_center()
		_body.add_child(col)


func _solid_rects() -> Array[Rect2]:
	var list: Array[Rect2] = [
		Rect2(0, 0, size.x, wall),
		Rect2(0, size.y - wall, size.x, wall),
		Rect2(0, 0, wall, size.y),
		Rect2(size.x - wall, 0, wall, size.y),
	]
	list.append_array(pillars)
	return list


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), floor_color)
	var step := 32.0
	var x := step
	while x < size.x:
		draw_line(Vector2(x, 0), Vector2(x, size.y), grid_color, 1.0)
		x += step
	var y := step
	while y < size.y:
		draw_line(Vector2(0, y), Vector2(size.x, y), grid_color, 1.0)
		y += step
	for r in _solid_rects():
		# Topo claro e frente escura: dá uma ideia de altura.
		draw_rect(r, wall_color.darkened(0.35))
		draw_rect(Rect2(r.position, Vector2(r.size.x, maxf(r.size.y - 5.0, 2.0))), wall_color)
		draw_rect(r, wall_color.darkened(0.55), false, 1.0)
