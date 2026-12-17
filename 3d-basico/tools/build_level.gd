extends SceneTree
# Gera level/test_level.tscn (cenário só com CSG) e assa a malha de navegação.
# Rode depois de build_scenes.gd:
# godot --headless --path . -s res://tools/build_level.gd

var lvl: Node3D
var geo: Node3D
var checker: ImageTexture


func add(parent: Node, child: Node, n := "") -> Node:
	if n != "":
		child.name = n
	parent.add_child(child)
	child.owner = lvl
	return child


func inst(path: String, parent: Node, n: String, pos: Vector3, yaw_deg := 0.0) -> Node3D:
	var node := (load(path) as PackedScene).instantiate() as Node3D
	node.position = pos
	node.rotation_degrees.y = yaw_deg
	add(parent, node, n)
	return node


func group(n: String, parent: Node = null) -> Node3D:
	return add(parent if parent else lvl, Node3D.new(), n) as Node3D


func link(from: Node, sig: String, to: Node, method: String) -> void:
	from.connect(sig, Callable(to, method), CONNECT_PERSIST)


## Material com xadrez de 1 m (triplanar), para ver distância e movimento.
func mat(color: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.albedo_texture = checker
	m.uv1_triplanar = true
	m.uv1_scale = Vector3(0.5, 0.5, 0.5)
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST_WITH_MIPMAPS
	return m


func box(n: String, size: Vector3, pos: Vector3, m: Material) -> CSGBox3D:
	var b := CSGBox3D.new()
	b.size = size
	b.position = pos
	b.material = m
	b.use_collision = true
	add(geo, b, n)
	return b


## Rampa que sobe em -Z, começando em `start` (pé da rampa, centro da largura).
func ramp(n: String, length: float, angle_deg: float, width: float, start: Vector3, m: Material) -> void:
	var h := length * tan(deg_to_rad(angle_deg))
	var r := CSGPolygon3D.new()
	r.polygon = PackedVector2Array([Vector2(0, 0), Vector2(length, 0), Vector2(length, h)])
	r.depth = width
	r.material = m
	r.use_collision = true
	r.rotation_degrees.y = 90.0  # +X local vira -Z
	r.position = start + Vector3(width * 0.5, 0, 0)  # extrusão vai para -X: centraliza
	add(geo, r, n)


func cyl(n: String, radius: float, height: float, pos: Vector3, m: Material) -> void:
	var c := CSGCylinder3D.new()
	c.radius = radius
	c.height = height
	c.sides = 16
	c.position = pos
	c.material = m
	c.use_collision = true
	add(geo, c, n)


func sign3d(text: String, pos: Vector3) -> void:
	var l := Label3D.new()
	l.text = text
	l.position = pos
	l.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y
	l.font_size = 40
	l.pixel_size = 0.008
	l.outline_size = 10
	add(lvl.get_node("Placas"), l, "Placa_" + text.get_slice("\n", 0).validate_node_name().replace(" ", ""))


## Título grande de cada área.
func area_title(text: String, pos: Vector3) -> void:
	var l := Label3D.new()
	l.text = text
	l.position = pos
	l.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y
	l.font_size = 96
	l.pixel_size = 0.008
	l.outline_size = 18
	l.modulate = Color(1, 0.85, 0.3)
	add(lvl.get_node("Placas"), l, "Area_" + text.validate_node_name().replace(" ", ""))


func make_checker() -> void:
	var img := Image.create(2, 2, false, Image.FORMAT_RGB8)
	img.set_pixel(0, 0, Color(1, 1, 1))
	img.set_pixel(1, 1, Color(1, 1, 1))
	img.set_pixel(1, 0, Color(0.72, 0.72, 0.72))
	img.set_pixel(0, 1, Color(0.72, 0.72, 0.72))
	img.generate_mipmaps()
	checker = ImageTexture.create_from_image(img)


# ---------------- ambiente ----------------

func build_environment() -> Dictionary:
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	sky.sky_material = ProceduralSkyMaterial.new()
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR  # barato no Compatibility
	env.ambient_light_color = Color(0.7, 0.75, 0.85)
	env.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.fog_enabled = true
	env.fog_density = 0.004
	env.fog_sky_affect = 0.4
	env.fog_sun_scatter = 0.2
	var we := WorldEnvironment.new()
	we.environment = env
	add(lvl, we, "WorldEnvironment")
	var sun := DirectionalLight3D.new()
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 50.0
	add(lvl, sun, "Sun")
	var moon := DirectionalLight3D.new()
	moon.light_color = Color(0.6, 0.7, 1.0)
	moon.shadow_enabled = false
	add(lvl, moon, "Moon")
	var dn := Node.new()
	dn.set_script(load("res://environment/day_night.gd"))
	add(lvl, dn, "DayNight")
	dn.set("sun", sun)
	dn.set("moon", moon)
	dn.set("world_environment", we)
	inst("res://environment/dust.tscn", lvl, "Dust", Vector3(0, 2.5, 2))
	return {"day_night": dn}


# ---------------- geometria estática (entra na navegação) ----------------

func build_geometry() -> void:
	var floor_m := mat(Color(0.36, 0.5, 0.36))
	var ramp_m := mat(Color(0.4, 0.55, 0.78))
	var step_m := mat(Color(0.8, 0.72, 0.45))
	var wall_m := mat(Color(0.62, 0.6, 0.58))
	var red_m := mat(Color(0.8, 0.35, 0.35))
	var arena_m := mat(Color(0.55, 0.42, 0.38))

	box("Chao", Vector3(80, 1, 80), Vector3(0, -0.5, 0), floor_m)

	# Rampas (oeste), sobem para -Z
	ramp("Rampa20", 6.0, 20.0, 3.0, Vector3(-7.5, 0, 0), ramp_m)
	ramp("Rampa35", 4.0, 35.0, 3.0, Vector3(-11.5, 0, 0), ramp_m)
	ramp("Rampa55", 2.5, 55.0, 3.0, Vector3(-15.5, 0, 0), red_m)

	# Escada de 0,2 m e plataformas com vão (leste)
	for i in 6:
		var h := 0.2 * (i + 1)
		box("Degrau%d" % i, Vector3(3, h, 0.5), Vector3(7, h * 0.5, -0.25 - 0.5 * i), step_m)
	box("Topo", Vector3(3, 1.2, 4), Vector3(7, 0.6, -5), step_m)
	box("Plataforma2", Vector3(3, 1.2, 4), Vector3(7, 0.6, -11.5), step_m)
	box("Plataforma3", Vector3(3, 1.2, 4), Vector3(7, 0.6, -20), step_m)
	box("Degrau30", Vector3(2.5, 0.3, 2), Vector3(11.5, 0.15, -1), step_m)
	box("Degrau50", Vector3(2.5, 0.5, 2), Vector3(14.5, 0.25, -1), red_m)

	# Túnel baixo (altura interna 1,3 m)
	box("TunelParedeE", Vector3(0.4, 1.3, 6), Vector3(-1.7, 0.65, -13), wall_m)
	box("TunelParedeD", Vector3(0.4, 1.3, 6), Vector3(1.7, 0.65, -13), wall_m)
	box("TunelTeto", Vector3(3.8, 0.4, 6), Vector3(0, 1.5, -13), wall_m)

	# Pilares e paredes: teste da câmera
	cyl("Pilar1", 0.5, 4.0, Vector3(-3, 2, 12), wall_m)
	cyl("Pilar2", 0.5, 4.0, Vector3(3, 2, 12), wall_m)
	box("ParedeL1", Vector3(10, 3, 0.5), Vector3(0, 1.5, 16), wall_m)
	box("ParedeL2", Vector3(0.5, 3, 6), Vector3(-5, 1.5, 13.25), wall_m)
	box("Marquise", Vector3(4, 0.3, 3), Vector3(2, 2.4, 14.2), wall_m)

	# Parede com 3 vãos de porta (zona de física, leste)
	for seg: Array in [[-10.0, -7.1], [-4.9, -1.1], [1.1, 4.9], [7.1, 10.0]]:
		var z0: float = seg[0]
		var z1: float = seg[1]
		box("ParedePortas%d" % int(z0), Vector3(0.4, 3, z1 - z0), Vector3(30, 1.5, (z0 + z1) * 0.5), wall_m)
	box("ParedePortasTopo", Vector3(0.4, 0.5, 20), Vector3(30, 2.75, 0), wall_m)

	# Plataformas móveis (oeste): ledges altas
	box("Ledge1", Vector3(4, 4.3, 6), Vector3(-28.5, 2.15, -10), step_m)
	box("Ledge2", Vector3(4, 4.3, 4), Vector3(-28.5, 2.15, -25.2), step_m)

	# Arena dos inimigos (sul), paredes de 2 m com entrada no norte
	box("ArenaN1", Vector3(10, 2, 0.4), Vector3(-7, 1, 20), arena_m)
	box("ArenaN2", Vector3(10, 2, 0.4), Vector3(7, 1, 20), arena_m)
	box("ArenaS", Vector3(24.4, 2, 0.4), Vector3(0, 1, 34), arena_m)
	box("ArenaO", Vector3(0.4, 2, 14), Vector3(-12, 1, 27), arena_m)
	box("ArenaL", Vector3(0.4, 2, 14), Vector3(12, 1, 27), arena_m)
	box("ArenaBloco1", Vector3(2, 2, 2), Vector3(-5, 1, 27), arena_m)
	box("ArenaBloco2", Vector3(2, 2, 2), Vector3(5, 1, 27), arena_m)
	cyl("ArenaPilar", 0.7, 3.0, Vector3(0, 1.5, 30.5), wall_m)
	box("ArenaPalco", Vector3(3, 1, 3), Vector3(9, 0.5, 28), step_m)  # inimigo pula (links)


## Pulos dos inimigos: NavigationLink3D liga o chão ao topo do palco (ida e volta).
func build_links() -> void:
	var links := group("LinksPulo")
	for pair: Array in [[Vector3(9, 0, 25.4), Vector3(9, 1, 27.4)], [Vector3(9, 0, 30.6), Vector3(9, 1, 28.6)],
			[Vector3(6.9, 0, 28), Vector3(8.4, 1, 28)]]:
		var l := NavigationLink3D.new()
		l.bidirectional = true
		l.start_position = pair[0]
		l.end_position = pair[1]
		add(links, l, "Link%d" % links.get_child_count())


func build_signs() -> void:
	area_title("1 · Rampas", Vector3(-11.5, 4.2, 2))
	area_title("2 · Degraus e pulo", Vector3(10.5, 3.8, 2))
	area_title("3 · Agachar", Vector3(0, 3.4, -9.5))
	area_title("4 · Câmera e paredes", Vector3(0, 4.6, 11))
	area_title("5 · Empurrar e carregar", Vector3(22, 3.8, 1))
	area_title("6 · Portas, botões, alavancas", Vector3(27.5, 4.6, 0))
	area_title("7 · Plataformas móveis", Vector3(-25.5, 6.5, -7))
	area_title("8 · Área de evento", Vector3(0, 3.8, -22.5))
	area_title("9 · Inimigos", Vector3(0, 4.2, 19))
	area_title("10 · Tochas, dia e noite", Vector3(-6.5, 3.6, 6))
	area_title("11 · Câmera: tremor e balanço", Vector3(15, 3.6, 8))
	sign3d("Pise no amarelo: terremoto\nB: balanço da cabeça (1ª pessoa)\nQueda alta também treme", Vector3(15, 2.0, 10.5))
	sign3d("Rampa 20°", Vector3(-7.5, 1.2, 1.5))
	sign3d("Rampa 35°", Vector3(-11.5, 1.2, 1.5))
	sign3d("Rampa 55°\n(íngreme demais)", Vector3(-15.5, 1.2, 1.5))
	sign3d("Degraus 0,2 m", Vector3(7, 1.0, 1.0))
	sign3d("Vão 2,5 m: pule", Vector3(7, 2.4, -7.5))
	sign3d("Vão 4,5 m: corra e pule", Vector3(7, 2.4, -15.5))
	sign3d("0,3 m: sobe andando", Vector3(11.5, 1.2, 0.5))
	sign3d("0,5 m: precisa pular", Vector3(14.5, 1.2, 0.5))
	sign3d("Túnel: agache", Vector3(0, 2.4, -9.5))
	sign3d("Câmera perto das paredes\n(não atravessa)", Vector3(0, 2.6, 10))
	sign3d("Empurre a caixa grande\naté a placa", Vector3(22, 2.2, 7))
	sign3d("Caixas pequenas e bola:\nE pega, clique arremessa", Vector3(22, 2.2, -1))
	sign3d("Porta da placa", Vector3(28.5, 2.6, 6))
	sign3d("Porta da alavanca", Vector3(28.5, 2.6, 0))
	sign3d("Porta: E abre", Vector3(28.5, 2.6, -6))
	sign3d("Botão: solta caixa", Vector3(28.5, 2.2, -9))
	sign3d("Elevador", Vector3(-24.8, 1.6, -7.5))
	sign3d("Plataforma que vai e volta", Vector3(-28.5, 5.6, -12))
	sign3d("Área de armadilha", Vector3(0, 2.4, -23))
	sign3d("Arena: inimigos patrulham\ne perseguem (F ou clique ataca)", Vector3(-7, 2.9, 19.6))
	sign3d("Palco: inimigo pula\n(NavigationLink3D)", Vector3(9, 2.6, 26.2))
	sign3d("Inimigos desviam\nuns dos outros", Vector3(7, 2.9, 19.6))
	sign3d("Porta fechada ou caixa parada:\na navegação se refaz", Vector3(27, 3.2, -3))
	sign3d("Tochas: E apaga/acende\nT pula 3 horas", Vector3(-6.5, 2.2, 6))


# ---------------- objetos com script ----------------

func build_physics_zone() -> Dictionary:
	var props := group("Objetos")
	inst("res://props/heavy_box.tscn", props, "CaixaPesada", Vector3(20, 0.6, 4))
	inst("res://props/crate.tscn", props, "Caixa1", Vector3(22, 0.3, -2))
	inst("res://props/crate.tscn", props, "Caixa2", Vector3(22.8, 0.3, -2))
	inst("res://props/crate.tscn", props, "Caixa3", Vector3(22.4, 0.9, -2))
	inst("res://props/ball.tscn", props, "Bola", Vector3(24, 0.3, -3))

	var mech := group("Mecanismos")
	# porta: raiz na dobradiça; yaw -90 faz a folha ir para +Z
	var door_plate := inst("res://mechanisms/door.tscn", mech, "PortaPlaca", Vector3(30, 0, 5), -90)
	door_plate.set("locked", true)
	var door_lever := inst("res://mechanisms/door.tscn", mech, "PortaAlavanca", Vector3(30, 0, -1), -90)
	door_lever.set("locked", true)
	inst("res://mechanisms/door.tscn", mech, "PortaE", Vector3(30, 0, -7), -90)
	var plate := inst("res://mechanisms/pressure_plate.tscn", mech, "Placa", Vector3(26, 0, 6))
	plate.set("min_mass", 10.0)  # só a caixa pesada (e o jogador) apertam
	link(plate, "changed", door_plate, "set_open")
	var lever := inst("res://mechanisms/lever.tscn", mech, "Alavanca", Vector3(27, 0, 1.5), 90)
	link(lever, "toggled", door_lever, "set_open")
	var button := inst("res://mechanisms/wall_button.tscn", mech, "Botao", Vector3(29.78, 1.3, -9), -90)
	link(button, "pressed", lvl, "spawn_crate")
	var crate_spawn := Marker3D.new()
	crate_spawn.position = Vector3(25, 4, -8)
	add(lvl, crate_spawn, "CrateSpawn")

	var plats := group("Plataformas")
	var elev := inst("res://moving_platform/moving_platform.tscn", plats, "Elevador", Vector3(-24.8, 0.15, -10))
	elev.set("offset", Vector3(0, 4.0, 0))
	elev.set("duration", 3.0)
	elev.set("wait", 1.5)
	var mover := inst("res://moving_platform/moving_platform.tscn", plats, "VaiVolta", Vector3(-28.5, 4.15, -14.6))
	mover.set("offset", Vector3(0, 0, -7.0))
	mover.set("duration", 3.5)
	mover.set("wait", 1.0)

	var trap := inst("res://trigger_area/trigger_area.tscn", lvl, "Armadilha", Vector3(0, 0, -26))
	((trap.get_node("Shape") as CollisionShape3D).shape as BoxShape3D).size = Vector3(5, 3, 5)
	var mark := MeshInstance3D.new()  # chão marcado, só visual
	var pm := PlaneMesh.new()
	pm.size = Vector2(5, 5)
	var mm := StandardMaterial3D.new()
	mm.albedo_color = Color(0.9, 0.2, 0.2, 0.45)
	mm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	pm.material = mm
	mark.mesh = pm
	mark.position.y = 0.02
	add(trap, mark, "Marca")
	link(trap, "triggered", lvl, "_on_trap_triggered")
	var quake := inst("res://trigger_area/trigger_area.tscn", lvl, "Terremoto", Vector3(15, 0, 8))
	((quake.get_node("Shape") as CollisionShape3D).shape as BoxShape3D).size = Vector3(3, 3, 3)
	var qm := mark.duplicate() as MeshInstance3D
	var qpm := PlaneMesh.new()
	qpm.size = Vector2(3, 3)
	var qmat := mm.duplicate() as StandardMaterial3D
	qmat.albedo_color = Color(1, 0.85, 0.2, 0.5)
	qpm.material = qmat
	qm.mesh = qpm
	add(quake, qm, "Marca")
	link(quake, "triggered", lvl, "_on_quake_triggered")
	var rain := Marker3D.new()
	rain.position = Vector3(0, 7, -26)
	add(lvl, rain, "RainPoint")

	var torches := group("Tochas")
	for p: Vector3 in [Vector3(-3.5, 0, 6), Vector3(3.5, 0, 6), Vector3(-11, 0, 21), Vector3(11, 0, 21),
			Vector3(-11, 0, 33), Vector3(11, 0, 33), Vector3(18, 0, 8), Vector3(18, 0, -8)]:
		inst("res://torch/torch.tscn", torches, "Tocha", p)
	return {"crate_spawn": crate_spawn, "rain": rain}


func build_enemies(player: Node3D) -> void:
	var enemies := group("Inimigos")
	var pts := group("PontosPatrulha")
	var routes := [
		[Vector3(-9, 0, 23), Vector3(-9, 0, 31.5), Vector3(-2, 0, 32)],
		[Vector3(9, 0, 31.5), Vector3(9, 0, 23), Vector3(2, 0, 24)],
		[Vector3(-6, 0, 23.5), Vector3(6, 0, 23.5)],
	]
	for r in routes.size():
		var markers: Array[Node3D] = []
		for i in (routes[r] as Array).size():
			var m := Marker3D.new()
			m.position = routes[r][i]
			add(pts, m, "R%d_%d" % [r, i])
			markers.append(m)
		var e := inst("res://enemy/enemy.tscn", enemies, "Inimigo%d" % r, routes[r][0])
		e.set("target", player)
		e.set("patrol_points", markers)
		link(e, "died", lvl, "_on_enemy_died")


func build_hud(player: Node, rig: Node, dn: Node) -> Node:
	var hud := CanvasLayer.new()
	hud.set_script(load("res://level/hud.gd"))
	add(lvl, hud, "HUD")
	var controls := label(hud, "Controles", 16)
	controls.text = "WASD / analógico esq.: andar\n" \
		+ "Mouse (segure botão dir.) / analógico dir.: câmera\n" \
		+ "Espaço / A: pular (segure = mais alto)\n" \
		+ "Shift / LB: correr    Ctrl ou C / B: agachar\n" \
		+ "E / X: interagir, pegar, soltar\n" \
		+ "Clique ou F / RB: atacar ou arremessar\n" \
		+ "V / Y: 1ª ↔ 3ª pessoa    B: balanço da cabeça\n" \
		+ "T: +3 horas    Esc / Start: pausa e save    Alt: soltar o mouse"
	controls.position = Vector2(16, 12)
	var state := label(hud, "Estado", 16)
	state.anchor_left = 1.0
	state.anchor_right = 1.0
	state.offset_left = -240
	state.offset_top = 12
	state.offset_right = -16
	var life := label(hud, "Vida", 22)
	life.anchor_top = 1.0
	life.anchor_bottom = 1.0
	life.offset_left = 16
	life.offset_top = -48
	life.add_theme_color_override("font_color", Color(1, 0.5, 0.5))
	var cross := centered(hud, "Mira", 26, 0)
	cross.text = "+"
	centered(hud, "Dica", 18, 40)
	var msg := centered(hud, "Mensagem", 28, -140)
	msg.add_theme_color_override("font_color", Color(1, 0.9, 0.5))
	hud.set("player", player)
	hud.set("camera_rig", rig)
	hud.set("interactor", player.get_node("Interactor"))
	hud.set("day_night", dn)
	hud.set("state_label", state)
	hud.set("life_label", life)
	hud.set("prompt_label", hud.get_node("Dica"))
	hud.set("message_label", msg)
	return hud


func label(parent: Node, n: String, size: int) -> Label:
	var l := Label.new()
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_constant_override("outline_size", 6)
	l.add_theme_color_override("font_outline_color", Color.BLACK)
	add(parent, l, n)
	return l


func centered(parent: Node, n: String, size: int, y: float) -> Label:
	var l := label(parent, n, size)
	l.set_anchors_preset(Control.PRESET_CENTER)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.offset_left = -400
	l.offset_right = 400
	l.offset_top = y - 20
	l.offset_bottom = y + 20
	return l


func bake_navigation(region: NavigationRegion3D) -> void:
	var nm := NavigationMesh.new()
	nm.agent_radius = 0.5  # múltiplos da célula (0,25)
	nm.agent_height = 2.0
	nm.agent_max_climb = 0.25
	nm.agent_max_slope = 45.0
	nm.geometry_parsed_geometry_type = NavigationMesh.PARSED_GEOMETRY_STATIC_COLLIDERS  # colisão do CSG
	# Só o grupo: chão e paredes, folhas das portas e obstáculos das caixas (NavRebaker refaz).
	nm.geometry_source_geometry_mode = NavigationMesh.SOURCE_GEOMETRY_GROUPS_WITH_CHILDREN
	nm.geometry_source_group_name = &"navigation_source"
	region.navigation_mesh = nm
	root.add_child(lvl)  # só a geometria, sem scripts, para assar
	await process_frame
	await process_frame
	region.bake_navigation_mesh(false)
	print("navegação: %d polígonos" % nm.get_polygon_count())
	root.remove_child(lvl)


func _initialize() -> void:
	make_checker()
	lvl = Node3D.new()
	lvl.name = "TestLevel"
	var region := NavigationRegion3D.new()
	add(lvl, region, "Navegacao")
	geo = group("Geometria", region)
	geo.add_to_group(&"navigation_source", true)
	build_geometry()
	build_links()
	await bake_navigation(region)

	lvl.set_script(load("res://level/level.gd"))
	var env := build_environment()
	group("Placas")
	build_signs()
	var zone := build_physics_zone()

	var spawn := Marker3D.new()
	spawn.position = Vector3(0, 0.1, 6)
	add(lvl, spawn, "Spawn")
	var player := inst("res://player/player.tscn", lvl, "Player", spawn.position)
	build_enemies(player)
	var hud := build_hud(player, player.get_node("CameraRig"), env.day_night)
	lvl.set("player", player)
	lvl.set("spawn", spawn)
	lvl.set("hud", hud)
	lvl.set("day_night", env.day_night)
	lvl.set("crate_scene", load("res://props/crate.tscn"))
	lvl.set("crate_spawn", zone.crate_spawn)
	lvl.set("rain_point", zone.rain)
	var rebaker := Node.new()
	rebaker.set_script(load("res://nav_rebake/nav_rebaker.gd"))
	add(lvl, rebaker, "NavRebaker")
	rebaker.set("region", region)
	lvl.set("nav_rebaker", rebaker)
	var pause := CanvasLayer.new()
	pause.set_script(load("res://menu/pause_menu.gd"))
	add(lvl, pause, "PauseMenu")
	lvl.set("pause_menu", pause)

	var ps := PackedScene.new()
	ps.pack(lvl)
	print("salvo -> ", error_string(ResourceSaver.save(ps, "res://level/test_level.tscn")))
	lvl.free()
	quit()
