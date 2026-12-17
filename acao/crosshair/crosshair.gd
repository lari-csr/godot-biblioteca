class_name Crosshair
extends Node2D
## Cursor de mira próprio (esconde o do sistema). Segue o ponto
## source.aim_point; sem source, segue o mouse. Mostra a recarga em volta.

@export var source: Node2D
@export var color: Color = Color(1, 1, 1)
@export var size: float = 6.0

## 0 a 1: arco de recarga (quem usa preenche).
var reload_progress: float = 0.0


func _ready() -> void:
	z_index = 100
	Input.mouse_mode = Input.MOUSE_MODE_HIDDEN


func _exit_tree() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func _process(_delta: float) -> void:
	var p: Variant = source.get("aim_point") if is_instance_valid(source) else null
	global_position = p if p is Vector2 else get_global_mouse_position()
	queue_redraw()


func _draw() -> void:
	var s := size
	for d: Vector2 in [Vector2.RIGHT, Vector2.LEFT, Vector2.UP, Vector2.DOWN]:
		draw_line(d * (s * 0.45), d * s, Color.BLACK, 3.0)
		draw_line(d * (s * 0.45), d * s, color, 1.0)
	draw_rect(Rect2(-0.5, -0.5, 1, 1), color)
	if reload_progress > 0.0:
		draw_arc(Vector2.ZERO, s + 3.0, -PI / 2.0, -PI / 2.0 + TAU * reload_progress, 24, Color(1, 0.85, 0.3), 2.0)
