@tool
extends AnimatableBody2D
## Plataforma que vai e volta. Quem está em cima é levado junto (AnimatableBody2D).
## A origem é o canto superior esquerdo.

@export var size := Vector2(96, 16):
	set(v):
		size = v
		_apply()
@export var travel := Vector2(256, 0): ## Deslocamento até o outro ponto.
	set(v):
		travel = v
		queue_redraw()
@export var duration := 2.0 ## Segundos de um ponto ao outro.
@export var pause := 0.4 ## Espera em cada ponta.
@export var one_way := false: ## Atravessável por baixo (e dá para descer apertando para baixo).
	set(v):
		one_way = v
		_apply()
@export_flags_2d_physics var solid_layer := 1
@export_flags_2d_physics var one_way_layer := 4
@export var color := Color(0.55, 0.6, 0.75)

var _start := Vector2.ZERO


func _ready() -> void:
	_apply()
	if Engine.is_editor_hint():
		return
	_start = position
	var tw := create_tween().set_loops().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	tw.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_property(self, "position", _start + travel, duration)
	tw.tween_interval(pause)
	tw.tween_property(self, "position", _start, duration)
	tw.tween_interval(pause)


func _apply() -> void:
	if not is_node_ready():
		return
	var cs: CollisionShape2D = $CollisionShape2D
	(cs.shape as RectangleShape2D).size = size
	cs.position = size / 2.0
	cs.one_way_collision = one_way
	collision_layer = one_way_layer if one_way else solid_layer
	queue_redraw()


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), color)
	draw_rect(Rect2(0, 0, size.x, 4), color.lightened(0.35))
	if Engine.is_editor_hint():
		# Mostra o caminho no editor.
		draw_dashed_line(size / 2.0, size / 2.0 + travel, Color(1, 1, 1, 0.5), 2.0, 8.0)
		draw_rect(Rect2(travel, size), Color(1, 1, 1, 0.4), false, 2.0)
