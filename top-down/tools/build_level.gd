extends SceneTree
# Monta res://level/test_level.tscn: 11 salas, uma para cada grupo de mecânicas.
# godot --headless --path . -s res://tools/build_level.gd
# Cada sala tem 40x23 tiles (640x368 px). A grade das salas:
#   (0,0) R1 Jogador   (1,0) R2 Ataque     (2,0) R3 Interagir     (3,0) R11 Aliado e chefe
#   (0,1)+(1,1) R5 Inimigos (larga)         (2,1) R4 Caixa e porta (3,1) R10 Furtividade
#   (0,2) R6 Buraco    (1,2) R7 Iluminação (2,2) R8 Combate       (3,2) R9 Status

const T := 16
const RW := 40
const RH := 23

const FLOOR_STONE := Vector2i(0, 0)
const FLOOR_CRACKED := Vector2i(1, 0)
const GRASS := Vector2i(2, 0)
const GRASS_FLOWERS := Vector2i(3, 0)
const WALL := Vector2i(4, 0)
const FLOOR_DARK := Vector2i(5, 0)
const FLOWERS := Vector2i(6, 0)
const PEBBLES := Vector2i(7, 0)
const COLUMN := Vector2i(0, 1)
const TREE := Vector2i(1, 1)

var rng := RandomNumberGenerator.new()
var level: Node2D
var floor_layer: TileMapLayer
var walls: TileMapLayer
var decor: TileMapLayer
var world: Node2D
var floor_objects: Node2D
var rooms: Node2D
var hud: CanvasLayer
var blocked := {}  # tiles com objeto (sem decoração em cima)


# --- Ajudantes ---

func at(x: float, y: float) -> Vector2:
	return Vector2(x * T + T / 2.0, y * T + T / 2.0)


func own(node: Node) -> void:
	node.owner = level


func add(parent: Node, path: String, x: float, y: float, props: Dictionary = {}) -> Node2D:
	var n := (load(path) as PackedScene).instantiate() as Node2D
	n.position = at(x, y)
	for k: String in props:
		n.set(k, props[k])
	parent.add_child(n)
	own(n)
	blocked[Vector2i(int(x), int(y))] = true
	return n


func sign_at(x: int, y: int, text: String) -> void:
	var s := add(world, "res://sign/sign_post.tscn", x, y, {"text": text})
	s.connect("read", Callable(hud, "show_dialog"), CONNECT_PERSIST)


func wall_rect(x0: int, y0: int, w: int, h: int) -> void:
	for y in range(y0, y0 + h):
		for x in range(x0, x0 + w):
			walls.set_cell(Vector2i(x, y), 0, WALL)
			blocked[Vector2i(x, y)] = true


func tall(x: int, y: int, atlas: Vector2i) -> void:
	decor.set_cell(Vector2i(x, y), 0, atlas)
	blocked[Vector2i(x, y)] = true
	blocked[Vector2i(x, y - 1)] = true


func pit(x: int, y: int, w: int, h: int) -> void:
	var p := add(floor_objects, "res://pit/pit.tscn", x + (w - 1) / 2.0, y + (h - 1) / 2.0, {"size_tiles": Vector2i(w, h)})
	p.name = "Pit"
	p.add_to_group("nav_source", true)
	for yy in range(y, y + h):
		for xx in range(x, x + w):
			blocked[Vector2i(xx, yy)] = true


## Chão, paredes da borda (com aberturas de 3 tiles) e o nó Room.
## exits: "n"/"s" -> coluna central (local), "e"/"w" -> linha central (local).
func room(cx: int, cy: int, units: int, title: String, floor_tile: Vector2i, exits: Dictionary, dark: bool = false) -> void:
	var ox := cx * RW
	var oy := cy * RH
	var w := RW * units
	for y in RH:
		for x in w:
			var tile := floor_tile
			if floor_tile == FLOOR_STONE and rng.randf() < 0.08:
				tile = FLOOR_CRACKED
			elif floor_tile == GRASS and rng.randf() < 0.15:
				tile = GRASS_FLOWERS
			floor_layer.set_cell(Vector2i(ox + x, oy + y), 0, tile)
	for x in w:
		for side in ["n", "s"]:
			var y := 0 if side == "n" else RH - 1
			if exits.has(side) and absi(x - int(exits[side])) <= 1:
				continue
			wall_rect(ox + x, oy + y, 1, 1)
	for y in RH:
		for side in ["w", "e"]:
			var x := 0 if side == "w" else w - 1
			if exits.has(side) and absi(y - int(exits[side])) <= 1:
				continue
			wall_rect(ox + x, oy + y, 1, 1)
	var r := (load("res://room/room.tscn") as PackedScene).instantiate() as Node2D
	r.name = "R%d" % (rooms.get_child_count() + 1)
	r.position = Vector2(ox * T, oy * T)
	r.set("size", Vector2(w * T, RH * T))
	r.set("title", title)
	r.set("dark", dark)
	rooms.add_child(r)
	own(r)


## Decoração solta (flores ou pedrinhas) onde não tem nada.
func scatter(x0: int, y0: int, w: int, h: int, atlas: Vector2i, count: int) -> void:
	for i in count:
		var c := Vector2i(rng.randi_range(x0 + 1, x0 + w - 2), rng.randi_range(y0 + 1, y0 + h - 2))
		if not blocked.has(c) and walls.get_cell_source_id(c) == -1:
			decor.set_cell(c, 0, atlas)


# --- Fase ---

func build() -> void:
	rng.seed = 7
	level = Node2D.new()
	level.name = "TestLevel"
	level.set_script(load("res://level/level.gd"))
	var tileset := load("res://tiles/tileset.tres") as TileSet

	floor_layer = TileMapLayer.new()
	floor_layer.name = "Floor"
	floor_layer.tile_set = tileset
	level.add_child(floor_layer)
	own(floor_layer)

	floor_objects = Node2D.new()
	floor_objects.name = "FloorObjects"
	level.add_child(floor_objects)
	own(floor_objects)

	# World ordena por Y: quem está mais abaixo fica na frente.
	world = Node2D.new()
	world.name = "World"
	world.y_sort_enabled = true
	level.add_child(world)
	own(world)
	walls = TileMapLayer.new()
	walls.name = "Walls"
	walls.tile_set = tileset
	walls.y_sort_enabled = true
	walls.add_to_group("nav_source", true)
	world.add_child(walls)
	own(walls)
	decor = TileMapLayer.new()
	decor.name = "Decor"
	decor.tile_set = tileset
	decor.y_sort_enabled = true
	decor.add_to_group("nav_source", true)
	world.add_child(decor)
	own(decor)

	rooms = Node2D.new()
	rooms.name = "Rooms"
	level.add_child(rooms)
	own(rooms)

	hud = CanvasLayer.new()
	hud.name = "HUD"
	hud.set_script(load("res://level/hud.gd"))

	room(0, 0, 1, "1. Andar, olhar e esquivar", GRASS, {"e": 11})
	room(1, 0, 1, "2. Ataque e sensação", FLOOR_STONE, {"w": 11, "e": 11})
	room(2, 0, 1, "3. Interagir: placa e baú", FLOOR_STONE, {"w": 11, "s": 20})
	room(2, 1, 1, "4. Caixa, botão, chave e porta", FLOOR_STONE, {"n": 20, "w": 11})
	room(0, 1, 2, "5. Inimigos: patrulha, visão e tiro", FLOOR_STONE, {"e": 11, "s": 20})
	room(0, 2, 1, "6. Buraco", FLOOR_STONE, {"n": 20, "e": 11})
	room(1, 2, 1, "7. Iluminação", FLOOR_DARK, {"w": 11, "e": 11}, true)
	room(2, 2, 1, "8. Combo, bloqueio e habilidades", FLOOR_STONE, {"w": 11, "e": 11})
	room(3, 2, 1, "9. Efeitos de status e inimigos novos", FLOOR_STONE, {"w": 11, "n": 20})
	room(3, 1, 1, "10. Furtividade", FLOOR_DARK, {"s": 20, "n": 20}, true)
	room(3, 0, 1, "11. Aliado e chefe", FLOOR_STONE, {"s": 20})

	room_1()
	room_2()
	room_3()
	room_4()
	room_5()
	room_6()
	room_7()
	room_8()
	room_9()
	room_10()
	room_11()

	var player := add(world, "res://player/player.tscn", 6, 11)
	player.name = "Player"

	scatter(0, 0, RW, RH, FLOWERS, 40)
	scatter(0, 0, RW, RH, PEBBLES, 10)
	for room_xy: Vector2i in [Vector2i(1, 0), Vector2i(2, 0), Vector2i(2, 1), Vector2i(0, 1), Vector2i(1, 1), Vector2i(0, 2)]:
		scatter(room_xy.x * RW, room_xy.y * RH, RW, RH, PEBBLES, 6)

	await bake_navigation()

	var mod := CanvasModulate.new()
	mod.name = "CanvasModulate"
	level.add_child(mod)
	own(mod)
	var cam := (load("res://room_camera/room_camera.tscn") as PackedScene).instantiate()
	cam.set("target", player)
	level.add_child(cam)
	own(cam)
	var stop := Node.new()
	stop.name = "HitStop"
	stop.set_script(load("res://hit_stop/hit_stop.gd"))
	level.add_child(stop)
	own(stop)
	level.add_child(hud)
	own(hud)


func room_1() -> void:
	# Colunas e árvores para passar atrás (ordenação por Y).
	for p: Vector2i in [Vector2i(14, 6), Vector2i(18, 6), Vector2i(14, 16), Vector2i(18, 16)]:
		tall(p.x, p.y, COLUMN)
	for p: Vector2i in [Vector2i(27, 5), Vector2i(31, 8), Vector2i(26, 14), Vector2i(32, 17), Vector2i(29, 11)]:
		tall(p.x, p.y, TREE)
	sign_at(4, 8, "Ande com WASD ou as setas (ou o analógico). Na diagonal você não fica mais rápido.\n"
		+ "A setinha amarela mostra para onde você olha. Espaço esquiva: durante a esquiva você não leva dano.\n"
		+ "Passe atrás das colunas e das árvores. A saída é à direita.")


func room_2() -> void:
	var ox := RW
	for p: Vector2i in [Vector2i(22, 7), Vector2i(26, 11), Vector2i(22, 15)]:
		add(world, "res://enemy/enemy.tscn", ox + p.x, p.y, {"can_see": false})
	for x in [6, 8, 10, 30, 32]:
		add(world, "res://breakable/pot.tscn", ox + x, 4)
	for x in [6, 8, 10, 12, 30, 32, 34]:
		add(world, "res://breakable/bush.tscn", ox + x, 18)
	sign_at(ox + 4, 8, "J (ou Z) ataca na direção em que você olha.\n"
		+ "Ao acertar, o jogo trava por um instante (hit stop), o inimigo pisca branco e a câmera treme.\n"
		+ "Vasos e mato quebram e às vezes soltam moedas e corações. Teclas 8, 9 e 0 desligam cada efeito.")


func room_3() -> void:
	var ox := RW * 2
	sign_at(ox + 10, 8, "Chegue perto de algo e o botão aparece em cima. Aperte E para interagir.\n"
		+ "Esta é uma placa. O baú ao lado tem moedas. A saída é para baixo.")
	add(world, "res://chest/chest.tscn", ox + 20, 8, {"item": load("res://pickup/items/coins_5.tres")})
	add(world, "res://breakable/pot.tscn", ox + 30, 6)
	add(world, "res://breakable/pot.tscn", ox + 32, 6)


func room_4() -> void:
	var ox := RW * 2
	var oy := RH
	# Parede interna com a porta A no meio; o baú com a chave fica atrás.
	for x in range(1, RW - 1):
		if absi(x - 20) > 1:
			wall_rect(ox + x, oy + 14, 1, 1)
	var door_a := add(world, "res://door/door.tscn", ox + 20, oy + 14, {"size_tiles": Vector2i(3, 1)})
	door_a.name = "DoorA"
	var button := add(floor_objects, "res://floor_button/floor_button.tscn", ox + 10, oy + 7)
	button.connect("pressed_changed", Callable(door_a, "set_open"), CONNECT_PERSIST)
	add(world, "res://crate/crate.tscn", ox + 14, oy + 7)
	add(world, "res://crate/crate.tscn", ox + 28, oy + 5)
	add(world, "res://crate/crate.tscn", ox + 30, oy + 9)
	add(world, "res://chest/chest.tscn", ox + 20, oy + 19, {"item": load("res://pickup/items/key.tres")})
	# Porta B (trancada) na parede da esquerda, leva para a sala 5.
	var door_b := add(world, "res://door/door.tscn", ox, oy + 11, {"size_tiles": Vector2i(1, 3), "needs_key": true})
	door_b.name = "DoorB"
	sign_at(ox + 24, oy + 3, "Ande contra a caixa para empurrar. Leve a caixa até o botão vermelho: a porta de baixo abre.\n"
		+ "Se você sair de cima do botão, a porta fecha. O baú lá embaixo tem a chave da porta da esquerda.")


func room_5() -> void:
	var oy := RH
	wall_rect(30, oy + 4, 4, 7)
	wall_rect(46, oy + 12, 4, 7)
	wall_rect(60, oy + 3, 4, 5)
	for p: Vector2i in [Vector2i(20, 8), Vector2i(20, 15), Vector2i(56, 10)]:
		tall(p.x, oy + p.y, COLUMN)
	add(world, "res://enemy/enemy.tscn", 40, oy + 5, {"patrol_points": PackedVector2Array([
		Vector2.ZERO, Vector2(12 * T, 0), Vector2(12 * T, 6 * T), Vector2(0, 6 * T)])})
	add(world, "res://enemy/enemy.tscn", 10, oy + 17, {"patrol_points": PackedVector2Array([
		Vector2.ZERO, Vector2(14 * T, 0)])})
	add(world, "res://enemy/shooter.tscn", 68, oy + 17, {"patrol_points": PackedVector2Array([
		Vector2.ZERO, Vector2(0, -6 * T)])})
	sign_at(75, oy + 7, "Inimigos patrulham por pontos. Se te veem (perto e sem parede no meio), aparece \"!\" e eles perseguem,\n"
		+ "desviando das paredes. Fora de vista por um tempo, aparece \"?\" e eles voltam.\n"
		+ "O roxo atira de longe e foge se você chega perto. Dá para rebater o tiro com a espada.")


func room_6() -> void:
	var oy := RH * 2
	pit(1, oy + 4, 15, 6)
	pit(23, oy + 4, 16, 6)
	pit(19, oy + 6, 1, 1)
	pit(21, oy + 8, 1, 1)
	pit(1, oy + 14, 38, 2)
	add(world, "res://pickup/pickup.tscn", 30, oy + 18, {"item": load("res://pickup/items/heart.tres")})
	for x in [8, 10, 12]:
		add(world, "res://pickup/pickup.tscn", x, oy + 18)
	sign_at(16, oy + 2, "Cair num buraco tira 1 coração e você volta para onde entrou na sala.\n"
		+ "Esquivando (Espaço) você passa por cima de buracos estreitos: tente pegar as moedas lá embaixo.")


func room_7() -> void:
	var ox := RW
	var oy := RH * 2
	for p: Vector2i in [Vector2i(8, 6), Vector2i(8, 16), Vector2i(20, 11), Vector2i(32, 6), Vector2i(32, 16)]:
		add(world, "res://torch/torch.tscn", ox + p.x, oy + p.y)
	for p: Vector2i in [Vector2i(14, 6), Vector2i(14, 17), Vector2i(26, 6), Vector2i(26, 17), Vector2i(20, 4), Vector2i(20, 19)]:
		tall(ox + p.x, oy + p.y, COLUMN)
	wall_rect(ox + 16, oy + 10, 1, 3)
	wall_rect(ox + 24, oy + 10, 1, 3)
	add(world, "res://enemy/enemy.tscn", ox + 22, oy + 20, {"patrol_points": PackedVector2Array([
		Vector2.ZERO, Vector2(10 * T, 0)])})
	sign_at(ox + 36, oy + 11, "Sala escura: CanvasModulate escurece tudo, a luz em volta do jogador e as tochas (PointLight2D) clareiam.\n"
		+ "Paredes e colunas fazem sombra (LightOccluder2D). Tecla 6 liga e desliga a luz, 7 as sombras.\n"
		+ "A saída à direita leva às salas de combate, status, furtividade e chefe.")


func room_8() -> void:
	var ox := RW * 2
	var oy := RH * 2
	# Bonecos de treino (não enxergam) e um atirador parado para treinar o parry.
	for p: Vector2i in [Vector2i(14, 7), Vector2i(14, 15), Vector2i(22, 11)]:
		add(world, "res://enemy/enemy.tscn", ox + p.x, oy + p.y, {"can_see": false})
	add(world, "res://enemy/shooter.tscn", ox + 33, oy + 5)
	for x in [28, 30, 32]:
		add(world, "res://breakable/pot.tscn", ox + x, oy + 19)
	sign_at(ox + 5, oy + 6, "Combo: aperte J de novo logo depois do golpe. O 3º golpe é mais forte. Tudo gasta stamina (barra verde).\n"
		+ "Q bloqueia golpes da frente (gasta stamina). Bloquear no instante certo = parry: atordoa ou desfaz o tiro.\n"
		+ "R giro, F investida (passa por buracos), G bola de fogo (queima). O ícone embaixo mostra a recarga.")


func room_9() -> void:
	var ox := RW * 3
	var oy := RH * 2
	var zones := {"poison": Vector2i(8, 6), "burn": Vector2i(16, 6), "slow": Vector2i(24, 6), "freeze": Vector2i(32, 6)}
	for id: String in zones:
		var z := add(floor_objects, "res://status_effects/status_zone.tscn", ox + zones[id].x, oy + zones[id].y,
			{"effect": load("res://status_effects/effects/%s.tres" % id), "size_tiles": Vector2i(3, 3)})
		z.name = "Zone_" + id
	add(world, "res://enemy/poison.tscn", ox + 12, oy + 15, {"patrol_points": PackedVector2Array([Vector2.ZERO, Vector2(8 * T, 0)])})
	add(world, "res://enemy/coward.tscn", ox + 28, oy + 16)
	add(world, "res://enemy/coward.tscn", ox + 32, oy + 12)
	sign_at(ox + 4, oy + 11, "Poças: verde = veneno, laranja = queimadura, azul = lentidão, ciano = congelado.\n"
		+ "Os ícones aparecem em cima da cabeça e no HUD. Inimigos também sofrem: leve-os até as poças.\n"
		+ "O verde envenena ao tocar. Os amarelos fogem quando a vida fica baixa.")


func room_10() -> void:
	var ox := RW * 3
	var oy := RH
	wall_rect(ox + 12, oy + 4, 1, 8)
	wall_rect(ox + 27, oy + 11, 1, 8)
	wall_rect(ox + 16, oy + 15, 6, 1)
	for p: Vector2i in [Vector2i(6, 6), Vector2i(33, 16), Vector2i(20, 8)]:
		add(world, "res://torch/torch.tscn", ox + p.x, oy + p.y)
	for p: Vector2i in [Vector2i(8, 15), Vector2i(9, 15), Vector2i(23, 5), Vector2i(31, 8), Vector2i(17, 19)]:
		add(world, "res://stealth/hide_bush.tscn", ox + p.x, oy + p.y)
	add(world, "res://stealth/closet.tscn", ox + 35, oy + 3)
	add(world, "res://stealth/closet.tscn", ox + 4, oy + 19)
	add(world, "res://enemy/guard.tscn", ox + 16, oy + 6, {"patrol_points": PackedVector2Array([
		Vector2.ZERO, Vector2(8 * T, 0), Vector2(8 * T, 6 * T), Vector2(0, 6 * T)])})
	add(world, "res://enemy/guard.tscn", ox + 30, oy + 18, {"patrol_points": PackedVector2Array([
		Vector2.ZERO, Vector2(0, -10 * T)])})
	add(world, "res://enemy/guard.tscn", ox + 6, oy + 11)
	sign_at(ox + 23, oy + 20, "O cone mostra o que o guarda vê. A barra enche: \"?\" ele vai olhar, \"!\" ele persegue.\n"
		+ "Shift corre (faz barulho), Ctrl/V agacha (silencioso, mais difícil de ver). No escuro ele vê menos; perto da tocha, normal.\n"
		+ "Moita e armário (E) escondem. T joga pedra para distrair. Atacar pelas costas sem ser visto derrota na hora.")


func room_11() -> void:
	var ox := RW * 3
	for p: Vector2i in [Vector2i(10, 6), Vector2i(30, 6), Vector2i(10, 16), Vector2i(30, 16)]:
		tall(ox + p.x, p.y, COLUMN)
	add(world, "res://ally/ally.tscn", ox + 24, 19)
	add(world, "res://boss/boss.tscn", ox + 20, 7)
	sign_at(ox + 16, 19, "O aliado (azul) segue você quando chega perto, ataca o inimigo mais próximo e reaparece se ficar preso.\n"
		+ "O chefe acorda quando você se aproxima. Ele avisa antes de cada golpe (área vermelha).\n"
		+ "Com menos vida ele muda de fase e ganha ataques novos. Fim da fase de teste!")


## Assa a navegação a partir das paredes e da decoração (grupo "nav_source").
func bake_navigation() -> void:
	var np := NavigationPolygon.new()
	np.parsed_geometry_type = NavigationPolygon.PARSED_GEOMETRY_STATIC_COLLIDERS
	np.parsed_collision_mask = 1
	np.source_geometry_mode = NavigationPolygon.SOURCE_GEOMETRY_GROUPS_WITH_CHILDREN
	np.source_geometry_group_name = &"nav_source"
	np.agent_radius = 6.0
	var size := Vector2(RW * 4 * T, RH * 3 * T)
	np.add_outline(PackedVector2Array([Vector2.ZERO, Vector2(size.x, 0), size, Vector2(0, size.y)]))
	# Assa numa cópia dentro da árvore (o bake precisa dos nós na árvore).
	var temp := Node2D.new()
	for layer in [walls, decor]:
		var copy := (layer as TileMapLayer).duplicate() as TileMapLayer
		copy.add_to_group("nav_source")
		temp.add_child(copy)
	# Buracos: o NavigationObstacle2D deles abre um vão na navegação.
	for p in floor_objects.get_children():
		if p.scene_file_path.contains("pit"):
			var copy := p.duplicate() as Node2D
			copy.add_to_group("nav_source")
			temp.add_child(copy)
	var region := NavigationRegion2D.new()
	region.navigation_polygon = np
	temp.add_child(region)
	root.add_child(temp)
	await process_frame
	region.bake_navigation_polygon(false)
	print("navegação: ", np.get_polygon_count(), " polígonos")
	region.navigation_polygon = null
	temp.free()
	var nav := NavigationRegion2D.new()
	nav.name = "Navigation"
	nav.navigation_polygon = np
	level.add_child(nav)
	own(nav)


func _initialize() -> void:
	await build()
	var ps := PackedScene.new()
	var err := ps.pack(level)
	if err == OK:
		err = ResourceSaver.save(ps, "res://level/test_level.tscn")
	print("test_level.tscn: ", error_string(err))
	level.free()
	quit()
