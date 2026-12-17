class_name TargetArrow
extends Node2D
## Seta curva de mira: de from até to. Verde quando está em um alvo válido.

@export var color: Color = Color(1, 0.9, 0.5)
@export var valid_color: Color = Color(0.4, 1, 0.5)
@export var segments: int = 14

var from: Vector2
var to: Vector2
var valid: bool = false


func show_arrow(p_from: Vector2, p_to: Vector2, p_valid: bool) -> void:
	from = p_from
	to = p_to
	valid = p_valid
	visible = true
	queue_redraw()


func _draw() -> void:
	var c := valid_color if valid else color
	var ctrl := (from + to) / 2.0 + Vector2(0, -minf(220.0, from.distance_to(to) * 0.5))
	for i in range(1, segments + 1):
		var t := float(i) / segments
		var p := from.lerp(ctrl, t).lerp(ctrl.lerp(to, t), t)
		if i < segments:
			draw_circle(p, 3.0 + 4.0 * t, Color(0, 0, 0, 0.5))
			draw_circle(p, 2.0 + 4.0 * t, c)
	# Ponta.
	var dir := (to - from.lerp(ctrl, 0.95).lerp(ctrl.lerp(to, 0.95), 0.95)).normalized()
	var n := Vector2(-dir.y, dir.x)
	var tip := PackedVector2Array([to + dir * 6, to - dir * 16 + n * 12, to - dir * 16 - n * 12])
	draw_colored_polygon(tip, Color(0, 0, 0, 0.5))
	draw_colored_polygon(PackedVector2Array([to + dir * 3, to - dir * 13 + n * 9, to - dir * 13 - n * 9]), c)
