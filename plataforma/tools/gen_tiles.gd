extends SceneTree
# Gera res://tiles/tiles.png (4 tiles de 32 px: grama, terra, tábua vazada, pedra).
# godot --headless --path . -s res://tools/gen_tiles.gd

const T := 32
var img: Image
var rng := RandomNumberGenerator.new()

func rect(x: int, y: int, w: int, h: int, c: Color) -> void:
	img.fill_rect(Rect2i(x, y, w, h), c)

func dots(ox: int, oy: int, h: int, c: Color, n: int) -> void:
	for i in n:
		rect(ox + rng.randi_range(1, T - 3), oy + rng.randi_range(0, h - 2), 2, 2, c)

func _init() -> void:
	rng.seed = 7
	img = Image.create(T * 4, T, false, Image.FORMAT_RGBA8)
	var dirt := Color(0.45, 0.3, 0.2)
	var dirt_dark := Color(0.36, 0.23, 0.15)
	# 0: grama (terra com topo verde)
	rect(0, 0, T, T, dirt)
	dots(0, 8, T - 8, dirt_dark, 9)
	rect(0, 0, T, 8, Color(0.35, 0.7, 0.3))
	rect(0, 0, T, 2, Color(0.55, 0.85, 0.45))
	for x in range(0, T, 4):
		rect(x, 8, 2, 2 + (x / 4) % 2 * 2, Color(0.35, 0.7, 0.3))
	# 1: terra
	rect(T, 0, T, T, dirt)
	dots(T, 0, T, dirt_dark, 12)
	# 2: tábua (plataforma vazada), só os 8 px de cima
	rect(T * 2, 0, T, 8, Color(0.76, 0.56, 0.32))
	rect(T * 2, 0, T, 2, Color(0.9, 0.72, 0.45))
	rect(T * 2, 7, T, 1, Color(0.5, 0.34, 0.18))
	rect(T * 2 + 3, 3, 2, 2, Color(0.4, 0.3, 0.2))
	rect(T * 2 + 27, 3, 2, 2, Color(0.4, 0.3, 0.2))
	rect(T * 2 + 6, 8, 3, 6, Color(0.5, 0.34, 0.18, 0.8))
	rect(T * 2 + 23, 8, 3, 6, Color(0.5, 0.34, 0.18, 0.8))
	# 3: pedra (tijolos)
	var stone := Color(0.42, 0.45, 0.53)
	var line := Color(0.3, 0.32, 0.4)
	rect(T * 3, 0, T, T, stone)
	rect(T * 3, 0, T, 2, stone.lightened(0.2))
	rect(T * 3, 15, T, 2, line)
	rect(T * 3, 30, T, 2, line)
	rect(T * 3, 0, 2, 15, line)
	rect(T * 3 + 16, 17, 2, 13, line)
	img.save_png("res://tiles/tiles.png")
	quit()
