@tool
class_name Pit
extends Area2D
## Buraco: quem tem fall_into_pit() e está em cima cai.
## Máscara: 2 "jogador" e 3 "inimigo". A área é um pouco menor que o desenho,
## então só cai quem passa do meio da borda.
## O NavigationObstacle2D filho tira o buraco da navegação (ao assar):
## coloque o buraco no grupo de origem do NavigationPolygon (modo "com filhos").

@export var size_tiles: Vector2i = Vector2i(2, 2):
	set(value):
		size_tiles = value
		_refresh()
@export var tile_size: int = 16
## Margem (px) da borda que ainda é seguro pisar.
@export var edge_margin: float = 5.0


func _ready() -> void:
	_refresh()


func _physics_process(_delta: float) -> void:
	if Engine.is_editor_hint():
		return
	for body in get_overlapping_bodies():
		if body.has_method("fall_into_pit"):
			body.fall_into_pit()


func _refresh() -> void:
	if not is_node_ready():
		return
	var shape := RectangleShape2D.new()
	shape.size = Vector2(size_tiles * tile_size) - Vector2.ONE * edge_margin * 2.0
	$Shape.shape = shape
	var h := Vector2(size_tiles * tile_size) / 2.0
	$NavObstacle.vertices = PackedVector2Array([-h, Vector2(h.x, -h.y), h, Vector2(-h.x, h.y)])
	queue_redraw()


func _draw() -> void:
	var size := Vector2(size_tiles * tile_size)
	var r := Rect2(-size / 2.0, size)
	draw_rect(r, Color(0.02, 0.02, 0.04))
	# Paredinha da borda de cima, para dar profundidade.
	draw_rect(Rect2(r.position, Vector2(size.x, 4)), Color(0.22, 0.2, 0.24))
	draw_rect(Rect2(r.position + Vector2(0, 4), Vector2(size.x, 2)), Color(0.12, 0.11, 0.14))
	draw_rect(r, Color(0.1, 0.09, 0.12), false, 1.0)
