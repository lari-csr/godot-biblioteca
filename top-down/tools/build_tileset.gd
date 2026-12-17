extends SceneTree
# Gera res://tiles/tileset.tres a partir de tiles.png (rode gen_tiles.gd e importe antes).
# godot --headless --path . -s res://tools/build_tileset.gd
# Parede: colisão (camada 1 "mundo") e sombra (oclusão). Coluna e árvore: 16x32, colisão e sombra só na base.

const T := 16

func square(x0: float, y0: float, x1: float, y1: float) -> PackedVector2Array:
	return PackedVector2Array([Vector2(x0, y0), Vector2(x1, y0), Vector2(x1, y1), Vector2(x0, y1)])

func occluder(points: PackedVector2Array) -> OccluderPolygon2D:
	var o := OccluderPolygon2D.new()
	o.polygon = points
	return o

func solid(d: TileData, points: PackedVector2Array) -> void:
	d.add_collision_polygon(0)
	d.set_collision_polygon_points(0, 0, points)
	d.add_occluder_polygon(0)
	d.set_occluder_polygon(0, 0, occluder(points))

func _init() -> void:
	var ts := TileSet.new()
	ts.tile_size = Vector2i(T, T)
	ts.add_physics_layer()
	ts.set_physics_layer_collision_layer(0, 1) # camada 1: mundo
	ts.set_physics_layer_collision_mask(0, 0)
	ts.add_occlusion_layer()

	var src := TileSetAtlasSource.new()
	src.texture = load("res://tiles/tiles.png")
	src.texture_region_size = Vector2i(T, T)
	ts.add_source(src, 0)
	for x in 8:
		src.create_tile(Vector2i(x, 0))
	src.create_tile(Vector2i(0, 1), Vector2i(1, 2)) # coluna
	src.create_tile(Vector2i(1, 1), Vector2i(1, 2)) # árvore

	# Decoração rasteira: ordena pelo topo do tile, fica sempre atrás de quem pisa nela.
	for x in [6, 7]:
		src.get_tile_data(Vector2i(x, 0), 0).y_sort_origin = -8
	var h := T / 2.0
	solid(src.get_tile_data(Vector2i(4, 0), 0), square(-h, -h, h, h))

	# Tiles altos: a imagem sobe 8 px (a base fica na célula); colisão e sombra na base.
	for x in 2:
		var d := src.get_tile_data(Vector2i(x, 1), 0)
		d.texture_origin = Vector2i(0, 8)
		d.y_sort_origin = 4
	solid(src.get_tile_data(Vector2i(0, 1), 0), square(-6, -4, 6, 8))
	solid(src.get_tile_data(Vector2i(1, 1), 0), square(-3, 0, 3, 7))

	var err := ResourceSaver.save(ts, "res://tiles/tileset.tres")
	print("tileset salvo: ", error_string(err))
	quit()
