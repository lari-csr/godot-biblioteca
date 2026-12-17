@tool
extends Area2D
## Escada: Area2D no grupo "ladder", na camada "escada".
## A origem é o topo (centro); desce "height" pixels. A área passa 8 px do topo
## para o jogador conseguir descer a partir de cima.

@export var height := 160.0:
	set(v):
		height = v
		_apply()
@export var width := 24.0:
	set(v):
		width = v
		_apply()
@export var color := Color(0.75, 0.55, 0.3)


func _ready() -> void:
	add_to_group("ladder")
	_apply()


func _apply() -> void:
	if not is_node_ready():
		return
	var cs: CollisionShape2D = $CollisionShape2D
	(cs.shape as RectangleShape2D).size = Vector2(width, height + 8.0)
	cs.position = Vector2(0.0, (height - 8.0) / 2.0)
	queue_redraw()


func _draw() -> void:
	var hw := width / 2.0
	draw_rect(Rect2(-hw, 0, 3, height), color)
	draw_rect(Rect2(hw - 3, 0, 3, height), color)
	for y in range(6, int(height), 12):
		draw_rect(Rect2(-hw, y, width, 3), color.darkened(0.15))
