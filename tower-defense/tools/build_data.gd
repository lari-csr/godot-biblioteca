extends SceneTree
# Cria map/tiles.tres, data/ (torres, inimigos, ondas) e as fases game/level_1.tscn e level_2.tscn.
# Sobrescreve mudanças feitas à mão nesses arquivos.
# godot --headless --path . -s res://tools/build_data.gd

const CELL := 48
const COLS := 22
const ROWS := 13
const GRASS := Vector2i(0, 0)
const PATH := Vector2i(1, 0)
const ROCK := Vector2i(2, 0)
const WATER := Vector2i(3, 0)

var tiles: TileSet
var en := {}   # id -> EnemyData


func _init() -> void:
	for d in ["res://data/towers", "res://data/enemies", "res://data/waves"]:
		DirAccess.make_dir_recursive_absolute(d)
	tiles = _tileset()
	_towers()
	_enemies()
	_level_1()
	_level_2()
	print("pronto")
	quit()


func _save(r: Resource, path: String) -> Resource:
	var err := ResourceSaver.save(r, path)
	if err != OK:
		push_error("falhou %s: %s" % [path, error_string(err)])
	return load(path)


# --- tiles (textura gerada aqui, sem arquivos externos) ---

func _tileset() -> TileSet:
	var img := Image.create(CELL * 4, CELL, false, Image.FORMAT_RGBA8)
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var grass := Color(0.32, 0.52, 0.3)
	var dirt := Color(0.7, 0.58, 0.4)
	for x in CELL:
		for y in CELL:
			var edge := x == 0 or y == 0
			# grama com pontinhos e borda leve (mostra a grade)
			var g := grass.darkened(0.08) if edge else grass
			if rng.randf() < 0.06:
				g = g.lightened(0.12)
			img.set_pixel(x, y, g)
			var d := dirt.darkened(0.06) if rng.randf() < 0.1 else dirt
			img.set_pixel(CELL + x, y, d)
			# pedra sobre grama
			img.set_pixel(CELL * 2 + x, y, g)
			var c := Vector2(x, y) - Vector2(24, 26)
			if (c * Vector2(1.0, 1.25)).length() < 19:
				var shade := 0.5 + 0.12 * clampf(-(c.x + c.y) / 20.0, -1, 1)
				img.set_pixel(CELL * 2 + x, y, Color(shade, shade, shade * 1.05))
			# água com ondinhas
			var w := Color(0.22, 0.45, 0.72)
			if (y + int(sin(x * 0.4) * 2.0)) % 12 == 0:
				w = w.lightened(0.25)
			img.set_pixel(CELL * 3 + x, y, w)
	var ts := TileSet.new()
	ts.tile_size = Vector2i(CELL, CELL)
	ts.add_custom_data_layer()
	ts.set_custom_data_layer_name(0, "buildable")
	ts.set_custom_data_layer_type(0, TYPE_BOOL)
	ts.add_custom_data_layer()
	ts.set_custom_data_layer_name(1, "walkable")
	ts.set_custom_data_layer_type(1, TYPE_BOOL)
	var src := TileSetAtlasSource.new()
	src.texture = ImageTexture.create_from_image(img)
	src.texture_region_size = Vector2i(CELL, CELL)
	for x in 4:
		src.create_tile(Vector2i(x, 0))
	ts.add_source(src, 0)
	# [pode construir, inimigo anda]
	var flags := {GRASS: [true, true], PATH: [false, true], ROCK: [false, false], WATER: [false, false]}
	for k: Vector2i in flags:
		var td := src.get_tile_data(k, 0)
		td.set_custom_data("buildable", flags[k][0])
		td.set_custom_data("walkable", flags[k][1])
	return _save(ts, "res://map/tiles.tres")


# --- torres ---

func _tower(id: String, name: String, kind: TowerData.Kind, cost: int, ups: Array[int], props: Dictionary) -> TowerData:
	var t := TowerData.new()
	t.id = id
	t.display_name = name
	t.kind = kind
	t.cost = cost
	t.upgrade_costs = ups
	for k: String in props:
		t.set(k, props[k])
	return _save(t, "res://data/towers/%s.tres" % id)


func _towers() -> void:
	_tower("rapida", "Rápida", TowerData.Kind.BULLET, 60, [50, 90], {
		description = "Tiros rápidos e fracos. Acerta voadores.", damage = 6.0, fire_rate = 4.0,
		attack_range = 130.0, projectile_speed = 750.0, color = Color(0.45, 0.75, 1.0)})
	_tower("canhao", "Canhão", TowerData.Kind.CANNON, 110, [90, 160], {
		description = "Dano em área. Não acerta voadores.", damage = 28.0, fire_rate = 0.75,
		attack_range = 150.0, damage_type = EnemyData.DamageType.EXPLOSIVE, hits_air = false,
		projectile_speed = 380.0, splash_radius = 55.0, turn_speed = 240.0, color = Color(1.0, 0.6, 0.25)})
	_tower("gelo", "Gelo", TowerData.Kind.FROST, 90, [70, 120], {
		description = "Deixa lento (em área pequena).", damage = 5.0, fire_rate = 1.1,
		attack_range = 125.0, damage_type = EnemyData.DamageType.ICE, projectile_speed = 520.0,
		splash_radius = 36.0, slow_amount = 0.45, slow_time = 2.0, damage_per_level = 1.3,
		color = Color(0.55, 0.9, 1.0)})
	_tower("laser", "Laser", TowerData.Kind.LASER, 140, [110, 180], {
		description = "Raio contínuo que queima.", damage = 24.0, attack_range = 140.0,
		damage_type = EnemyData.DamageType.ENERGY, burn_dps = 6.0, burn_time = 2.5, turn_speed = 300.0,
		color = Color(1.0, 0.35, 0.85)})
	_tower("suporte", "Suporte", TowerData.Kind.SUPPORT, 120, [100, 160], {
		description = "Não ataca. Dá dano e velocidade às torres no alcance.", damage = 0.0,
		attack_range = 100.0, support_damage = 0.25, support_rate = 0.15, color = Color(1.0, 0.85, 0.3)})


# --- inimigos ---

func _enemy(id: String, name: String, props: Dictionary) -> EnemyData:
	var e := EnemyData.new()
	e.id = id
	e.display_name = name
	for k: String in props:
		e.set(k, props[k])
	en[id] = _save(e, "res://data/enemies/%s.tres" % id)
	return en[id]


func _enemies() -> void:
	_enemy("comum", "Comum", {max_hp = 40.0, speed = 55.0, reward = 5, color = Color(0.45, 0.85, 0.4), size = 11.0})
	_enemy("rapido", "Rápido", {max_hp = 26.0, speed = 115.0, reward = 5, color = Color(1.0, 0.85, 0.3),
		shape = EnemyData.Shape.TRIANGLE, size = 10.0})
	_enemy("blindado", "Blindado", {max_hp = 120.0, speed = 42.0, reward = 11, color = Color(0.6, 0.62, 0.68),
		shape = EnemyData.Shape.SQUARE, size = 12.0, resist_type = EnemyData.DamageType.PHYSICAL, resist = 0.75,
		slow_resist = 0.2})
	_enemy("voador", "Voador", {max_hp = 45.0, speed = 70.0, reward = 8, color = Color(0.5, 0.8, 1.0),
		shape = EnemyData.Shape.DIAMOND, size = 11.0, flying = true})
	_enemy("filhote", "Filhote", {max_hp = 16.0, speed = 80.0, reward = 2, color = Color(0.8, 0.55, 1.0), size = 7.0})
	_enemy("divisor", "Divisor", {max_hp = 95.0, speed = 48.0, reward = 8, color = Color(0.65, 0.4, 0.95),
		shape = EnemyData.Shape.BLOB, size = 15.0, split_into = en["filhote"], split_count = 3})
	_enemy("chefe", "Chefe", {max_hp = 1200.0, speed = 30.0, reward = 150, lives_cost = 5,
		color = Color(0.9, 0.25, 0.3), shape = EnemyData.Shape.CROWN, size = 20.0, slow_resist = 0.6})


# --- ondas ---

## g: [inimigo, quantidade, intervalo, espera, caminho]
func _wave(file: String, hp_mult: float, bonus: int, groups: Array) -> WaveData:
	var w := WaveData.new()
	w.hp_mult = hp_mult
	w.clear_bonus = bonus
	for g: Array in groups:
		var wg := WaveGroup.new()
		wg.enemy = en[g[0]]
		wg.count = g[1]
		wg.interval = g[2]
		wg.delay = g[3]
		wg.path = g[4]
		w.groups.append(wg)
	return _save(w, "res://data/waves/%s.tres" % file)


func _waves(prefix: String, hp: float) -> Array[WaveData]:
	var list: Array[WaveData] = [
		_wave(prefix + "_01", 1.0 * hp, 20, [["comum", 10, 1.0, 0.0, 0]]),
		_wave(prefix + "_02", 1.1 * hp, 25, [["comum", 8, 0.9, 0.0, 0], ["comum", 8, 0.9, 2.0, 1]]),
		_wave(prefix + "_03", 1.15 * hp, 30, [["rapido", 10, 0.6, 0.0, 0], ["comum", 8, 1.0, 1.0, 1]]),
		_wave(prefix + "_04", 1.2 * hp, 35, [["blindado", 6, 1.6, 0.0, 1], ["comum", 10, 0.8, 3.0, 0]]),
		_wave(prefix + "_05", 1.3 * hp, 40, [["voador", 8, 1.0, 0.0, 0], ["rapido", 10, 0.5, 4.0, 1]]),
		_wave(prefix + "_06", 1.4 * hp, 45, [["divisor", 5, 2.0, 0.0, 0], ["blindado", 6, 1.5, 3.0, 1]]),
		_wave(prefix + "_07", 1.6 * hp, 50, [["rapido", 14, 0.4, 0.0, 0], ["voador", 8, 0.9, 2.0, 1],
			["blindado", 8, 1.2, 6.0, 0], ["divisor", 4, 2.0, 8.0, 1]]),
		_wave(prefix + "_08", 1.6 * hp, 0, [["comum", 12, 0.7, 0.0, 0], ["comum", 12, 0.7, 0.0, 1],
			["chefe", 1, 1.0, 5.0, 0], ["blindado", 6, 1.3, 7.0, 1]]),
	]
	return list


# --- fases ---

func _center(c: Vector2i) -> Vector2:
	return Vector2(c) * CELL + Vector2(CELL, CELL) / 2.0


func _new_level(name: String, title: String) -> LevelMap:
	var lm := LevelMap.new()
	lm.name = name
	lm.title = title
	var g := TileMapLayer.new()
	g.name = "Ground"
	g.tile_set = tiles
	lm.add_child(g)
	g.owner = lm
	for x in COLS:
		for y in ROWS:
			g.set_cell(Vector2i(x, y), 0, GRASS)
	return lm


func _add(lm: LevelMap, n: Node, parent: Node = null) -> Node:
	(parent if parent else lm).add_child(n)
	n.owner = lm
	return n


func _cells(lm: LevelMap, cells: Array, atlas: Vector2i) -> void:
	var g: TileMapLayer = lm.get_node("Ground")
	for c: Vector2i in cells:
		g.set_cell(c, 0, atlas)


func _pack(lm: LevelMap, path: String) -> void:
	var ps := PackedScene.new()
	var err := ps.pack(lm)
	if err == OK:
		err = ResourceSaver.save(ps, path)
	print(path, ": ", error_string(err))
	lm.free()


func _level_1() -> void:
	var lm := _new_level("Fase1", "Vale das Duas Trilhas")
	lm.start_money = 250
	lm.time_between_waves = 15.0
	lm.waves = _waves("fase1", 1.0)
	var paths := _add(lm, Node2D.new())
	paths.name = "Paths"
	var routes := [
		[Vector2i(-1, 2), Vector2i(6, 2), Vector2i(6, 6), Vector2i(11, 6), Vector2i(11, 10), Vector2i(17, 10), Vector2i(17, 4), Vector2i(20, 4)],
		[Vector2i(-1, 10), Vector2i(6, 10), Vector2i(6, 6), Vector2i(11, 6), Vector2i(11, 10), Vector2i(17, 10), Vector2i(17, 4), Vector2i(20, 4)],
	]
	for i in routes.size():
		var p := Path2D.new()
		p.name = "Caminho%d" % (i + 1)
		p.curve = Curve2D.new()
		for c: Vector2i in routes[i]:
			p.curve.add_point(_center(c))
		_add(lm, p, paths)
	var base := Base.new()
	base.name = "Base"
	base.position = _center(Vector2i(20, 4))
	base.max_lives = 20
	_add(lm, base)
	_cells(lm, [Vector2i(2, 5), Vector2i(3, 6), Vector2i(9, 1), Vector2i(14, 12), Vector2i(19, 8), Vector2i(13, 3),
		Vector2i(21, 0), Vector2i(0, 6), Vector2i(8, 11)], ROCK)
	_cells(lm, [Vector2i(14, 6), Vector2i(15, 6), Vector2i(14, 7), Vector2i(15, 7), Vector2i(20, 12), Vector2i(21, 12),
		Vector2i(21, 11)], WATER)
	lm.paint()
	_pack(lm, "res://game/level_1.tscn")


func _level_2() -> void:
	var lm := _new_level("Fase2", "Campo Aberto")
	lm.maze_mode = true
	lm.start_money = 320
	lm.time_between_waves = 18.0
	lm.waves = _waves("fase2", 1.15)
	var spawns := _add(lm, Node2D.new())
	spawns.name = "Spawns"
	for i in 2:
		var m := Marker2D.new()
		m.name = "Entrada%d" % (i + 1)
		m.position = _center(Vector2i(0, 3 if i == 0 else 9))
		_add(lm, m, spawns)
	var base := Base.new()
	base.name = "Base"
	base.position = _center(Vector2i(21, 6))
	base.max_lives = 20
	_add(lm, base)
	# paredes de pedra que criam corredores; água no meio
	var rocks: Array = []
	for y in range(0, 5):
		rocks.append(Vector2i(7, y))
	for y in range(8, 13):
		rocks.append(Vector2i(14, y))
	rocks.append_array([Vector2i(3, 6), Vector2i(18, 2), Vector2i(19, 10), Vector2i(11, 0), Vector2i(4, 12)])
	_cells(lm, rocks, ROCK)
	_cells(lm, [Vector2i(10, 6), Vector2i(11, 6), Vector2i(10, 7), Vector2i(11, 7)], WATER)
	# entradas e base: não dá para construir
	_cells(lm, [Vector2i(0, 3), Vector2i(0, 9), Vector2i(21, 6)], PATH)
	_pack(lm, "res://game/level_2.tscn")
