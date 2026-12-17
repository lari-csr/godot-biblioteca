extends SceneTree
# Gera res://tiles/tileset.tres a partir de tiles.png (rode gen_tiles.gd e importe antes).
# godot --headless --path . -s res://tools/build_tileset.gd

const T := 32

func _init() -> void:
	var ts := TileSet.new()
	ts.tile_size = Vector2i(T, T)
	# Camada física 0: chão sólido (camada 1 "mundo").
	ts.add_physics_layer()
	ts.set_physics_layer_collision_layer(0, 1)
	ts.set_physics_layer_collision_mask(0, 0)
	# Camada física 1: plataforma vazada (camada 3, valor 4).
	ts.add_physics_layer()
	ts.set_physics_layer_collision_layer(1, 4)
	ts.set_physics_layer_collision_mask(1, 0)

	var src := TileSetAtlasSource.new()
	src.texture = load("res://tiles/tiles.png")
	src.texture_region_size = Vector2i(T, T)
	ts.add_source(src, 0)
	for x in 4:
		src.create_tile(Vector2i(x, 0))

	var h := T / 2.0
	var full := PackedVector2Array([Vector2(-h, -h), Vector2(h, -h), Vector2(h, h), Vector2(-h, h)])
	for x: int in [0, 1, 3]:
		var d := src.get_tile_data(Vector2i(x, 0), 0)
		d.add_collision_polygon(0)
		d.set_collision_polygon_points(0, 0, full)
	var plank := PackedVector2Array([Vector2(-h, -h), Vector2(h, -h), Vector2(h, -h + 8), Vector2(-h, -h + 8)])
	var pd := src.get_tile_data(Vector2i(2, 0), 0)
	pd.add_collision_polygon(1)
	pd.set_collision_polygon_points(1, 0, plank)
	pd.set_collision_polygon_one_way(1, 0, true)

	var err := ResourceSaver.save(ts, "res://tiles/tileset.tres")
	print("tileset salvo: ", error_string(err))
	quit()
