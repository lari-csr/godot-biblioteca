@tool
extends Area2D
## Espinhos: chama hurt() em quem encostar.

@export var width := 96.0:
	set(v):
		width = v
		_update()
@export var color := Color(0.9, 0.25, 0.3):
	set(v):
		color = v
		_update()


func _ready() -> void:
	_update()
	if not Engine.is_editor_hint():
		body_entered.connect(_on_body_entered)


func _update() -> void:
	if not is_node_ready():
		return
	# Desenha triângulos lado a lado.
	var tri := 16.0
	var n := maxi(int(width / tri), 1)
	var pts := PackedVector2Array()
	for i in n:
		var x := -width / 2 + i * (width / n)
		pts.append_array([Vector2(x, 0), Vector2(x + width / n / 2, -tri), Vector2(x + width / n, 0)])
	var poly: Polygon2D = $Polygon2D
	poly.polygon = pts
	poly.color = color
	var shape := RectangleShape2D.new()
	shape.size = Vector2(width - 8, tri - 4)
	$CollisionShape2D.shape = shape
	$CollisionShape2D.position = Vector2(0, -(tri - 4) / 2)


func _on_body_entered(body: Node2D) -> void:
	if body.has_method("hurt"):
		body.hurt()
