class_name VNBackground
extends Control
## Cenário da visual novel desenhado com formas: parque no fim de tarde ou à noite.

## "dusk" (fim de tarde) ou "night" (noite).
@export var time_of_day: String = "dusk":
	set(v):
		time_of_day = v
		queue_redraw()


func _draw() -> void:
	var night := time_of_day == "night"
	var top := Color(0.08, 0.1, 0.25) if night else Color(0.35, 0.3, 0.6)
	var bottom := Color(0.2, 0.18, 0.35) if night else Color(1, 0.6, 0.4)
	for i in 24:
		var t := i / 23.0
		draw_rect(Rect2(0, i * 20, 1280, 21), top.lerp(bottom, t))
	if night:
		draw_circle(Vector2(1050, 110), 40, Color(0.95, 0.95, 0.8))
		draw_circle(Vector2(1068, 98), 36, top.lerp(bottom, 0.2))
		var rng := RandomNumberGenerator.new()
		rng.seed = 3
		for i in 60:
			draw_circle(Vector2(rng.randf_range(0, 1280), rng.randf_range(0, 380)), rng.randf_range(0.8, 2.0), Color(1, 1, 0.9, rng.randf_range(0.4, 1)))
	else:
		draw_circle(Vector2(980, 380), 70, Color(1, 0.85, 0.5))
	# Morros e chão.
	var hill := Color(0.12, 0.2, 0.2) if night else Color(0.35, 0.45, 0.35)
	var hills := PackedVector2Array([Vector2(0, 430)])
	for x in range(0, 1300, 40):
		hills.append(Vector2(x, 400 + sin(x * 0.006) * 30))
	hills.append(Vector2(1280, 720))
	hills.append(Vector2(0, 720))
	draw_colored_polygon(hills, hill)
	draw_rect(Rect2(0, 470, 1280, 250), Color(0.1, 0.16, 0.12) if night else Color(0.3, 0.5, 0.3))
	# Árvore grande.
	var trunk := Color(0.2, 0.13, 0.1) if night else Color(0.4, 0.27, 0.18)
	var leaves := Color(0.08, 0.2, 0.12) if night else Color(0.22, 0.45, 0.25)
	draw_rect(Rect2(560, 180, 50, 320), trunk)
	for c in [Vector2(585, 170), Vector2(520, 210), Vector2(650, 210), Vector2(585, 110)]:
		draw_circle(c, 85, leaves)
	if night:
		# Olhos da gata no galho.
		draw_circle(Vector2(570, 130), 5, Color(1, 0.95, 0.3))
		draw_circle(Vector2(588, 130), 5, Color(1, 0.95, 0.3))
	# Cerca viva e banco.
	for x in range(0, 1280, 50):
		draw_circle(Vector2(x + 25, 470), 32, leaves.lightened(0.08))
	draw_rect(Rect2(880, 520, 220, 14), trunk)
	draw_rect(Rect2(890, 534, 12, 40), trunk)
	draw_rect(Rect2(1078, 534, 12, 40), trunk)
	draw_rect(Rect2(880, 490, 220, 10), trunk)
