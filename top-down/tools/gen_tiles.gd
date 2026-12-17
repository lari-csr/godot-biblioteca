extends SceneTree
# Gera res://tiles/tiles.png (tiles de 16 px).
# Linha 0: piso de pedra, piso rachado, grama, grama 2, parede, piso escuro, flores, pedrinhas.
# Linhas 1-2: decoração alta (16x32): coluna e árvore.
# godot --headless --path . -s res://tools/gen_tiles.gd

const T := 16
var img: Image
var rng := RandomNumberGenerator.new()

func rect(x: int, y: int, w: int, h: int, c: Color) -> void:
	img.fill_rect(Rect2i(x, y, w, h), c)

func disc(cx: float, cy: float, r: float, c: Color) -> void:
	for y in range(int(cy - r), int(cy + r) + 1):
		for x in range(int(cx - r), int(cx + r) + 1):
			if Vector2(x + 0.5, y + 0.5).distance_to(Vector2(cx, cy)) <= r:
				img.set_pixel(x, y, c)

func speckles(ox: int, oy: int, c: Color, n: int) -> void:
	for i in n:
		rect(ox + rng.randi_range(0, T - 2), oy + rng.randi_range(0, T - 2), 1, 1, c)

func stone_floor(ox: int, base: Color, cracked: bool) -> void:
	rect(ox, 0, T, T, base)
	var line := base.darkened(0.25)
	rect(ox, 7, T, 1, line)
	rect(ox, 15, T, 1, line)
	rect(ox + 7, 0, 1, 7, line)
	rect(ox + 15, 8, 1, 7, line)
	rect(ox, 0, T, 1, base.lightened(0.08))
	speckles(ox, 0, base.darkened(0.12), 6)
	if cracked:
		for p: Vector2i in [Vector2i(3, 9), Vector2i(4, 10), Vector2i(5, 10), Vector2i(6, 11), Vector2i(10, 2), Vector2i(11, 3), Vector2i(11, 4)]:
			rect(ox + p.x, p.y, 1, 1, line)

func grass(ox: int, flowers: bool) -> void:
	var g := Color(0.28, 0.52, 0.3)
	rect(ox, 0, T, T, g)
	speckles(ox, 0, g.lightened(0.15), 10)
	speckles(ox, 0, g.darkened(0.15), 8)
	if flowers:
		rect(ox + 3, 4, 1, 1, Color(0.95, 0.9, 0.5))
		rect(ox + 11, 10, 1, 1, Color(0.95, 0.6, 0.7))

func _init() -> void:
	rng.seed = 11
	img = Image.create(T * 8, T * 3, false, Image.FORMAT_RGBA8)
	stone_floor(0, Color(0.36, 0.37, 0.43), false)
	stone_floor(T, Color(0.36, 0.37, 0.43), true)
	grass(T * 2, false)
	grass(T * 3, true)
	# 4: parede (topo claro, frente de tijolos mais escura)
	var top := Color(0.6, 0.55, 0.5)
	var front := Color(0.42, 0.36, 0.33)
	rect(T * 4, 0, T, 10, top)
	rect(T * 4, 0, T, 1, top.lightened(0.15))
	rect(T * 4, 9, T, 1, top.darkened(0.2))
	rect(T * 4, 10, T, 6, front)
	rect(T * 4, 12, T, 1, front.darkened(0.25))
	rect(T * 4 + 5, 10, 1, 2, front.darkened(0.25))
	rect(T * 4 + 11, 13, 1, 3, front.darkened(0.25))
	# 5: piso escuro (sala sem luz)
	stone_floor(T * 5, Color(0.25, 0.22, 0.26), false)
	# 6: flores (decoração sem colisão)
	for p: Vector2i in [Vector2i(3, 4), Vector2i(10, 6), Vector2i(6, 11), Vector2i(12, 12)]:
		rect(T * 6 + p.x, p.y + 1, 1, 2, Color(0.2, 0.45, 0.22))
		rect(T * 6 + p.x - 1, p.y, 3, 1, Color(0.95, 0.8, 0.35))
		rect(T * 6 + p.x, p.y - 1, 1, 3, Color(0.95, 0.8, 0.35))
		rect(T * 6 + p.x, p.y, 1, 1, Color(0.9, 0.4, 0.3))
	# 7: pedrinhas
	disc(T * 7 + 4.5, 5.5, 2.0, Color(0.55, 0.55, 0.6))
	disc(T * 7 + 11.5, 10.5, 2.5, Color(0.5, 0.5, 0.56))
	disc(T * 7 + 6.5, 12.5, 1.5, Color(0.6, 0.6, 0.65))
	# Coluna (x 0, linhas 1-2): base, fuste com sombra, capitel
	var col := Color(0.72, 0.7, 0.66)
	rect(3, T + 4, 10, 3, col.lightened(0.1))
	rect(4, T + 7, 8, 21, col)
	rect(9, T + 7, 3, 21, col.darkened(0.2))
	rect(6, T + 7, 1, 21, col.lightened(0.15))
	rect(2, T + 27, 12, 4, col.darkened(0.1))
	rect(2, T + 30, 12, 1, col.darkened(0.35))
	# Árvore (x 1, linhas 1-2): tronco e copa
	rect(T + 6, T + 20, 4, 11, Color(0.42, 0.28, 0.18))
	rect(T + 8, T + 20, 2, 11, Color(0.33, 0.21, 0.13))
	disc(T + 8, T + 11, 7.5, Color(0.18, 0.4, 0.22))
	disc(T + 7, T + 10, 6.0, Color(0.24, 0.5, 0.27))
	disc(T + 6, T + 8, 2.5, Color(0.34, 0.62, 0.36))
	rect(T + 4, T + 30, 8, 1, Color(0, 0, 0, 0.35))
	DirAccess.make_dir_recursive_absolute("res://tiles")
	img.save_png("res://tiles/tiles.png")
	print("tiles.png salvo")
	quit()
