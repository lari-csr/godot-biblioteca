@tool
extends Area2D
## Espinhos: chama die() em quem encostar e emite "touched".
## A origem é o canto inferior esquerdo; a fileira vai para a direita.

signal touched(body: Node2D)

@export var width := 32.0:
	set(v):
		width = v
		_apply()
@export var spike_width := 16.0
@export var spike_height := 14.0
@export var color := Color(0.85, 0.87, 0.92)


func _ready() -> void:
	_apply()
	if not Engine.is_editor_hint():
		body_entered.connect(_on_body_entered)


func _apply() -> void:
	if not is_node_ready():
		return
	var cs: CollisionShape2D = $CollisionShape2D
	(cs.shape as RectangleShape2D).size = Vector2(width - 6.0, spike_height - 4.0)
	cs.position = Vector2(width / 2.0, -(spike_height - 4.0) / 2.0)
	queue_redraw()


func _on_body_entered(body: Node2D) -> void:
	touched.emit(body)
	if body.has_method("die"):
		body.call("die")


func _draw() -> void:
	var n := maxi(1, roundi(width / spike_width))
	var w := width / n
	for i in n:
		var x := i * w
		draw_colored_polygon(PackedVector2Array([
			Vector2(x, 0), Vector2(x + w / 2.0, -spike_height), Vector2(x + w, 0)]), color)
		draw_line(Vector2(x + w / 2.0, -spike_height), Vector2(x + w, 0), color.darkened(0.3), 1.0)
