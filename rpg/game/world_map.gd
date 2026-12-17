class_name WorldMap
extends Node2D
## Desenha a vila e os campos e cria as paredes (StaticBody2D).

const SIZE := Vector2(2400, 1400)
const FIELD := Rect2(1500, 140, 860, 1120)
const GATE := Vector2(560, 680)  # y de início e fim do portão

## [retângulo, cor do telhado, nome]
var buildings: Array = [
	[Rect2(100, 100, 240, 170), Color(0.55, 0.3, 0.25), "Sua casa"],
	[Rect2(460, 90, 260, 170), Color(0.75, 0.45, 0.2), "Loja"],
	[Rect2(860, 90, 260, 170), Color(0.35, 0.35, 0.4), "Forja"],
	[Rect2(160, 920, 340, 180), Color(0.5, 0.25, 0.3), "Taverna"],
	[Rect2(680, 960, 220, 150), Color(0.3, 0.5, 0.35), "Casa da Lia"],
	[Rect2(1000, 960, 220, 150), Color(0.4, 0.35, 0.55), "Casa do Tomé"],
]
var trees: Array[Vector2] = [Vector2(60, 450), Vector2(380, 640), Vector2(1250, 300), Vector2(1300, 880),
	Vector2(80, 1250), Vector2(600, 1300), Vector2(1250, 1300), Vector2(420, 380), Vector2(1350, 120),
	Vector2(1650, 1150), Vector2(2250, 1150), Vector2(1900, 250), Vector2(2280, 650)]


func _ready() -> void:
	z_index = -10
	var body := StaticBody2D.new()
	body.collision_layer = 1
	add_child(body)
	for b: Array in buildings:
		_box(body, b[0])
	for t in trees:
		_circle(body, t, 16)
	_circle(body, Vector2(650, 600), 28)  # poço
	# bordas do mapa
	_box(body, Rect2(-40, -40, SIZE.x + 80, 40))
	_box(body, Rect2(-40, SIZE.y, SIZE.x + 80, 40))
	_box(body, Rect2(-40, 0, 40, SIZE.y))
	_box(body, Rect2(SIZE.x, 0, 40, SIZE.y))
	# cerca dos campos com portão
	var f := FIELD
	_box(body, Rect2(f.position.x, f.position.y, f.size.x, 8))
	_box(body, Rect2(f.position.x, f.end.y - 8, f.size.x, 8))
	_box(body, Rect2(f.end.x - 8, f.position.y, 8, f.size.y))
	_box(body, Rect2(f.position.x, f.position.y, 8, GATE.x - f.position.y))
	_box(body, Rect2(f.position.x, GATE.y, 8, f.end.y - GATE.y))


func _box(body: StaticBody2D, r: Rect2) -> void:
	var s := CollisionShape2D.new()
	var rs := RectangleShape2D.new()
	rs.size = r.size
	s.shape = rs
	s.position = r.get_center()
	body.add_child(s)


func _circle(body: StaticBody2D, p: Vector2, radius: float) -> void:
	var s := CollisionShape2D.new()
	var c := CircleShape2D.new()
	c.radius = radius
	s.shape = c
	s.position = p
	body.add_child(s)


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, SIZE), Color(0.38, 0.6, 0.32))
	# campos (mais escuros)
	draw_rect(FIELD, Color(0.3, 0.45, 0.26))
	var rng := RandomNumberGenerator.new()
	rng.seed = 3
	for i in 260:
		var p := Vector2(rng.randf() * SIZE.x, rng.randf() * SIZE.y)
		draw_line(p, p + Vector2(rng.randf_range(-2, 2), -6), Color(0.3, 0.5, 0.25, 0.7), 2.0)
	# caminhos
	var road := Color(0.72, 0.62, 0.45)
	draw_rect(Rect2(0, 570, 1520, 70), road)
	draw_rect(Rect2(590, 250, 70, 900), road)
	draw_rect(Rect2(180, 250, 1000, 60), road)
	draw_rect(Rect2(220, 1080, 1000, 70), road)
	draw_circle(Vector2(650, 600), 120, road)
	# poço
	draw_circle(Vector2(650, 600), 28, Color(0.5, 0.5, 0.55))
	draw_circle(Vector2(650, 600), 18, Color(0.15, 0.25, 0.4))
	# casas
	var font := ThemeDB.fallback_font
	for b: Array in buildings:
		var r: Rect2 = b[0]
		draw_rect(r.grow(4), Color(0, 0, 0, 0.2))
		draw_rect(r, Color(0.8, 0.72, 0.6))
		var roof: Color = b[1]
		draw_rect(Rect2(r.position, Vector2(r.size.x, r.size.y * 0.7)), roof)
		for k in 5:
			var y := r.position.y + k * r.size.y * 0.14
			draw_line(Vector2(r.position.x, y), Vector2(r.end.x, y), roof.darkened(0.2), 2.0)
		draw_rect(Rect2(r.get_center().x - 14, r.end.y - 34, 28, 34), Color(0.4, 0.25, 0.15))
		var w := font.get_string_size(b[2], HORIZONTAL_ALIGNMENT_LEFT, -1, 18).x
		draw_string_outline(font, Vector2(r.get_center().x - w / 2.0, r.position.y + 40), b[2], HORIZONTAL_ALIGNMENT_LEFT, -1, 18, 4, Color(0, 0, 0, 0.6))
		draw_string(font, Vector2(r.get_center().x - w / 2.0, r.position.y + 40), b[2], HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color.WHITE)
	# cerca
	var f := FIELD
	var fence := Color(0.5, 0.35, 0.2)
	for seg: Array in [[f.position, Vector2(f.end.x, f.position.y)], [Vector2(f.position.x, f.end.y), f.end],
			[Vector2(f.end.x, f.position.y), f.end], [f.position, Vector2(f.position.x, GATE.x)],
			[Vector2(f.position.x, GATE.y), Vector2(f.position.x, f.end.y)]]:
		draw_line(seg[0], seg[1], fence, 6.0)
		var a: Vector2 = seg[0]
		var bb: Vector2 = seg[1]
		var n := int(a.distance_to(bb) / 30.0)
		for i in n + 1:
			draw_circle(a.lerp(bb, float(i) / maxf(n, 1)), 5.0, fence.darkened(0.2))
	draw_string_outline(font, Vector2(1380, 545), "Campos (perigo!)", HORIZONTAL_ALIGNMENT_LEFT, -1, 18, 4, Color.BLACK)
	draw_string(font, Vector2(1380, 545), "Campos (perigo!)", HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color(1, 0.6, 0.5))
	# árvores
	for t in trees:
		draw_circle(t + Vector2(4, 8), 26, Color(0, 0, 0, 0.2))
		draw_rect(Rect2(t + Vector2(-5, 0), Vector2(10, 18)), Color(0.45, 0.3, 0.18))
		draw_circle(t + Vector2(0, -8), 26, Color(0.2, 0.45, 0.22))
		draw_circle(t + Vector2(-8, -14), 14, Color(0.28, 0.55, 0.28))
