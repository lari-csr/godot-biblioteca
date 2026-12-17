extends "res://level/level.gd"
## Masmorra aleatória: monta as salas do DungeonGenerator em tempo de execução.
## - Portas fecham ao entrar numa sala com inimigos e abrem quando todos morrem.
## - A porta do chefe precisa da chave (sala de chave).
## - Minimapa no HUD revela as salas visitadas.
## - F2 (ação "new_dungeon") gera outra com semente nova.
## Usa a mesma estrutura da fase de teste (World/Player, Rooms, HUD...).

signal generated(seed_value: int)
signal room_cleared(cell: Vector2i)

@export_group("Masmorra")
## 0 = semente aleatória.
@export var seed_value: int = 0
@export var room_count: int = 8
@export var enemies_min: int = 2
@export var enemies_max: int = 4
## Chance de uma sala de inimigos ser escura (com tochas e guardas).
@export_range(0.0, 1.0) var dark_chance: float = 0.25
@export var enemy_scenes: Array[PackedScene] = []
@export var guard_scene: PackedScene
@export var boss_scene: PackedScene
@export var ally_scene: PackedScene
@export var door_scene: PackedScene
@export var chest_scene: PackedScene
@export var torch_scene: PackedScene
@export var room_scene: PackedScene
@export var key_item: ItemData
@export var treasure_item: ItemData

const T := 16
const RW := 40
const RH := 23
## Tile do meio da sala (onde ficam as aberturas).
const MID_X := 20
const MID_Y := 11
const WALL := Vector2i(4, 0)
const FLOOR_STONE := Vector2i(0, 0)
const FLOOR_CRACKED := Vector2i(1, 0)
const FLOOR_DARK := Vector2i(5, 0)
const COLUMN := Vector2i(0, 1)
## Direção -> [lado, tiles da porta]
const SIDES := {Vector2i.RIGHT: "e", Vector2i.LEFT: "w", Vector2i.DOWN: "s", Vector2i.UP: "n"}

var gen: DungeonGenerator
var visited: Dictionary = {}       # célula -> true
var cleared: Dictionary = {}       # célula -> true
var _cell_of_room: Dictionary = {} # Room -> célula
var _doors: Dictionary = {}        # célula -> Array[Door]
var _alive: Dictionary = {}        # célula -> quantos inimigos vivos
var _minimap: Control
var _rng := RandomNumberGenerator.new()

@onready var _floor: TileMapLayer = $Floor
@onready var _walls: TileMapLayer = $World/Walls
@onready var _decor: TileMapLayer = $World/Decor
@onready var _world: Node2D = $World
@onready var _nav: NavigationRegion2D = $Navigation


func _ready() -> void:
	# Precisa empurrar mais que a porta (16 px) para ela fechar atrás do jogador.
	enter_push = 30.0
	_build(seed_value if seed_value != 0 else randi_range(1, 999999))
	_bake_navigation()
	super._ready()
	room_entered.connect(_on_room_entered)
	_minimap = Control.new()
	_minimap.size = hud.side_slot.size
	_minimap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_minimap.draw.connect(_draw_minimap)
	hud.side_slot.add_child(_minimap)
	_on_room_entered(_room)
	hud.flash_message("Semente: %d  (F2 = outra masmorra)" % gen.seed_value, 2.5)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("new_dungeon") and not _changing:
		get_viewport().set_input_as_handled()
		regenerate(randi_range(1, 999999))
		return
	super._unhandled_input(event)


## Apaga tudo e gera outra masmorra.
func regenerate(new_seed: int) -> void:
	_clear()
	_build(new_seed)
	_bake_navigation()
	_collect_rooms()
	_hook_actors()
	player.respawn()
	_room = _room_at(player.global_position)
	camera.snap_to_room(_room.rect())
	hud.set_room(_room.title)
	hud.hide_boss()
	_apply_lighting(true)
	_on_room_entered(_room)
	hud.flash_message("Semente: %d" % new_seed, 2.0)


func _clear() -> void:
	_floor.clear()
	_walls.clear()
	_decor.clear()
	for parent: Node in [_world, $FloorObjects, $Rooms]:
		for c in parent.get_children():
			if c == player or c == _walls or c == _decor:
				continue
			parent.remove_child(c)
			c.queue_free()
	visited.clear()
	cleared.clear()
	_cell_of_room.clear()
	_doors.clear()
	_alive.clear()


# --- Montar ---

func _build(s: int) -> void:
	seed_value = s
	gen = DungeonGenerator.new(s, room_count)
	_rng.seed = s
	for cell: Vector2i in gen.rooms:
		_build_room(gen.room(cell))
	var start := _origin(gen.start)
	player.global_position = start + Vector2(RW * T / 2.0, RH * T / 2.0 + 24)
	player.respawn_point = player.global_position
	generated.emit(s)


## Canto de cima/esquerda da sala, em pixels.
func _origin(cell: Vector2i) -> Vector2:
	return Vector2(cell.x * RW * T, cell.y * RH * T)


func _tile(cell: Vector2i, x: float, y: float) -> Vector2:
	return _origin(cell) + Vector2(x * T + T / 2.0, y * T + T / 2.0)


func _build_room(spec: DungeonGenerator.RoomSpec) -> void:
	var cell := spec.cell
	var dark := spec.kind == DungeonGenerator.Kind.ENEMIES and _rng.randf() < dark_chance
	var o := Vector2i(cell.x * RW, cell.y * RH)
	var exits: Array[Vector2i] = []
	for n in spec.links:
		exits.append(n - cell)
	# Chão
	for y in RH:
		for x in RW:
			var t := FLOOR_DARK if dark else (FLOOR_CRACKED if _rng.randf() < 0.08 else FLOOR_STONE)
			_floor.set_cell(o + Vector2i(x, y), 0, t)
	# Paredes da borda com abertura de 3 tiles no meio de cada ligação.
	for x in RW:
		for y: int in [0, RH - 1]:
			var dir := Vector2i.UP if y == 0 else Vector2i.DOWN
			if not (dir in exits and absi(x - MID_X) <= 1):
				_walls.set_cell(o + Vector2i(x, y), 0, WALL)
	for y in RH:
		for x: int in [0, RW - 1]:
			var dir := Vector2i.LEFT if x == 0 else Vector2i.RIGHT
			if not (dir in exits and absi(y - MID_Y) <= 1):
				_walls.set_cell(o + Vector2i(x, y), 0, WALL)
	# Colunas em cantos seguros (fora das linhas do meio).
	for p: Vector2i in [Vector2i(10, 6), Vector2i(29, 6), Vector2i(10, 16), Vector2i(29, 16)]:
		if spec.kind != DungeonGenerator.Kind.START and _rng.randf() < 0.5:
			_decor.set_cell(o + p, 0, COLUMN)
	# Nó Room
	var r := room_scene.instantiate() as Room
	r.position = _origin(cell)
	r.size = Vector2(RW * T, RH * T)
	r.title = "%s  (%d,%d)" % [DungeonGenerator.KIND_NAMES[spec.kind], cell.x, cell.y]
	r.dark = dark
	$Rooms.add_child(r)
	_cell_of_room[r] = cell
	# Portas: uma em cada abertura, do lado de dentro desta sala.
	_doors[cell] = []
	for dir in exits:
		var d := door_scene.instantiate() as Node2D
		var at := Vector2(MID_X, MID_Y)
		match dir:
			Vector2i.UP: at.y = 0
			Vector2i.DOWN: at.y = RH - 1
			Vector2i.LEFT: at.x = 0
			Vector2i.RIGHT: at.x = RW - 1
		d.position = _tile(cell, at.x, at.y)
		d.set("size_tiles", Vector2i(3, 1) if dir.y != 0 else Vector2i(1, 3))
		d.set("is_open", true)
		# A porta do chefe fica trancada do lado de fora.
		if cell == gen.locked[0] and cell + dir == gen.locked[1]:
			d.set("needs_key", true)
			d.set("is_open", false)
		_world.add_child(d)
		(_doors[cell] as Array).append(d)
	_fill_room(spec, dark)


func _fill_room(spec: DungeonGenerator.RoomSpec, dark: bool) -> void:
	var cell := spec.cell
	var mid := Vector2(MID_X, MID_Y)
	_alive[cell] = 0
	match spec.kind:
		DungeonGenerator.Kind.START:
			if ally_scene:
				_spawn(ally_scene, _tile(cell, mid.x + 4, mid.y + 3))
		DungeonGenerator.Kind.TREASURE:
			var c := _spawn(chest_scene, _tile(cell, mid.x, mid.y))
			c.set("item", treasure_item)
		DungeonGenerator.Kind.KEY:
			var c := _spawn(chest_scene, _tile(cell, mid.x, mid.y))
			c.set("item", key_item)
			_spawn_enemies(cell, 1, false)
		DungeonGenerator.Kind.BOSS:
			var b := _spawn(boss_scene, _tile(cell, mid.x, mid.y - 2))
			_track(cell, b)
		DungeonGenerator.Kind.ENEMIES:
			_spawn_enemies(cell, _rng.randi_range(enemies_min, enemies_max), dark)
	if dark and torch_scene:
		for p: Vector2 in [Vector2(5, 4), Vector2(34, 18)]:
			_spawn(torch_scene, _tile(cell, p.x, p.y))


func _spawn_enemies(cell: Vector2i, count: int, dark: bool) -> void:
	var spots: Array[Vector2] = [Vector2(8, 5), Vector2(31, 5), Vector2(8, 17), Vector2(31, 17), Vector2(20, 5), Vector2(20, 17)]
	for i in count:
		var spot: Vector2 = spots.pop_at(_rng.randi_range(0, spots.size() - 1))
		var scene: PackedScene = guard_scene if dark and guard_scene else enemy_scenes[_rng.randi_range(0, enemy_scenes.size() - 1)]
		var e := _spawn(scene, _tile(cell, spot.x, spot.y))
		# Patrulha curta de ida e volta.
		e.set("patrol_points", PackedVector2Array([Vector2.ZERO, Vector2(_rng.randi_range(-4, 4) * T, _rng.randi_range(2, 4) * T * (1 if spot.y < 11 else -1))]))
		_track(cell, e)


func _spawn(scene: PackedScene, at: Vector2) -> Node2D:
	var n := scene.instantiate() as Node2D
	n.position = at
	_world.add_child(n)
	return n


## Conta o inimigo; quando todos da sala morrem, ela fica limpa.
func _track(cell: Vector2i, e: Node) -> void:
	_alive[cell] += 1
	e.connect("died", func() -> void:
		_alive[cell] -= 1
		if _alive[cell] <= 0:
			_clear_room(cell))


func _bake_navigation() -> void:
	var np := NavigationPolygon.new()
	np.parsed_geometry_type = NavigationPolygon.PARSED_GEOMETRY_STATIC_COLLIDERS
	np.parsed_collision_mask = 1
	np.source_geometry_mode = NavigationPolygon.SOURCE_GEOMETRY_GROUPS_WITH_CHILDREN
	np.source_geometry_group_name = &"nav_source"
	np.agent_radius = 6.0
	var b := gen.bounds()
	var p0 := Vector2(b.position.x * RW * T, b.position.y * RH * T)
	var p1 := Vector2(b.end.x * RW * T, b.end.y * RH * T)
	np.add_outline(PackedVector2Array([p0, Vector2(p1.x, p0.y), p1, Vector2(p0.x, p1.y)]))
	_nav.navigation_polygon = np
	_nav.bake_navigation_polygon(false)


# --- Portas e salas ---

func _on_room_entered(room: Room) -> void:
	var cell: Vector2i = _cell_of_room.get(room, gen.start)
	visited[cell] = true
	if _alive.get(cell, 0) > 0 and not cleared.has(cell):
		_set_doors(cell, false)
		hud.flash_message("Derrote todos os inimigos!", 1.2)
	if _minimap:
		_minimap.queue_redraw()


func _clear_room(cell: Vector2i) -> void:
	if cleared.has(cell):
		return
	cleared[cell] = true
	_set_doors(cell, true)
	room_cleared.emit(cell)
	if cell == gen.boss:
		hud.flash_message("Masmorra vencida! F2 gera outra.", 3.0)
	else:
		hud.flash_message("Sala limpa!", 1.0)
	_minimap.queue_redraw()


## Abre ou fecha as portas da sala (a trancada com chave não muda).
func _set_doors(cell: Vector2i, open: bool) -> void:
	for d: Node in _doors.get(cell, []):
		if is_instance_valid(d) and not d.get("needs_key"):
			d.call("set_open", open)


# --- Minimapa ---

func _draw_minimap() -> void:
	var b := gen.bounds()
	var cs := minf(10.0, minf(_minimap.size.x / b.size.x, (_minimap.size.y - 14) / b.size.y))
	var size := Vector2(cs * 1.6, cs) - Vector2(2, 2)
	var cur: Vector2i = _cell_of_room.get(_room, gen.start)
	var font := ThemeDB.fallback_font
	_minimap.draw_rect(Rect2(Vector2.ZERO, Vector2(b.size.x * cs * 1.6, b.size.y * cs) + Vector2(4, 4)), Color(0, 0, 0, 0.55))
	for cell: Vector2i in gen.rooms:
		if not visited.has(cell):
			continue
		var at := Vector2((cell.x - b.position.x) * cs * 1.6, (cell.y - b.position.y) * cs) + Vector2(3, 3)
		var col := Color(0.55, 0.6, 0.7)
		if cleared.has(cell):
			col = Color(0.45, 0.7, 0.5)
		if cell == cur:
			col = Color(1, 0.95, 0.6)
		_minimap.draw_rect(Rect2(at, size), col)
		# ligações
		for n in gen.room(cell).links:
			var d := Vector2(n - cell)
			_minimap.draw_rect(Rect2(at + size / 2.0 + d * size / 2.0 - Vector2(1, 1), Vector2(2, 2)), col)
		var mark := ""
		match gen.room(cell).kind:
			DungeonGenerator.Kind.BOSS: mark = "B"
			DungeonGenerator.Kind.KEY: mark = "K"
			DungeonGenerator.Kind.TREASURE: mark = "T"
		if mark != "":
			_minimap.draw_string(font, at + Vector2(size.x / 2.0 - 2, size.y - 1), mark, HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color.BLACK)
	var text := "semente %d  F2" % gen.seed_value
	var y := b.size.y * cs + 14
	_minimap.draw_string_outline(font, Vector2(2, y), text, HORIZONTAL_ALIGNMENT_LEFT, -1, 8, 3, Color.BLACK)
	_minimap.draw_string(font, Vector2(2, y), text, HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color(0.9, 0.9, 1))
