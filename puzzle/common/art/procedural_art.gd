class_name ProceduralArt
extends RefCounted
## Gera uma imagem colorida (sem assets) para os puzzles de imagem.


static func make(size: Vector2i, seed_value: int = 1) -> ImageTexture:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var img := Image.create(size.x, size.y, false, Image.FORMAT_RGBA8)
	var top := Color.from_hsv(rng.randf(), 0.5, 0.95)
	var bottom := Color.from_hsv(fmod(top.h + 0.35, 1.0), 0.6, 0.55)
	# Céu em degradê
	for y in size.y:
		var row := top.lerp(bottom, float(y) / size.y)
		for x in size.x:
			img.set_pixel(x, y, row)
	# Sol
	var sun := Vector2(size) * Vector2(rng.randf_range(0.6, 0.8), rng.randf_range(0.2, 0.35))
	_disc(img, sun, size.y * 0.13, Color(1, 0.95, 0.6))
	# Montanhas
	for layer in 3:
		var col := bottom.darkened(0.15 + layer * 0.15)
		var base := size.y * (0.55 + layer * 0.13)
		var phase := rng.randf() * TAU
		var freq := rng.randf_range(1.5, 3.0)
		for x in size.x:
			var h := base + sin(x / float(size.x) * TAU * freq / 2.0 + phase) * size.y * 0.08
			for y in range(int(h), size.y):
				img.set_pixel(x, y, col)
	# Árvores
	for i in 7:
		var x := rng.randf_range(0.05, 0.95) * size.x
		var y := size.y * rng.randf_range(0.8, 0.95)
		_disc(img, Vector2(x, y - size.y * 0.06), size.y * 0.05, Color(0.15, 0.4, 0.25))
		img.fill_rect(Rect2i(int(x) - 1, int(y - size.y * 0.03), 3, int(size.y * 0.05)), Color(0.3, 0.2, 0.12))
	return ImageTexture.create_from_image(img)


static func _disc(img: Image, c: Vector2, r: float, col: Color) -> void:
	for y in range(maxi(0, int(c.y - r)), mini(img.get_height(), int(c.y + r) + 1)):
		for x in range(maxi(0, int(c.x - r)), mini(img.get_width(), int(c.x + r) + 1)):
			if Vector2(x, y).distance_to(c) <= r:
				img.set_pixel(x, y, col)
