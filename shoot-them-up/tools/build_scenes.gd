extends SceneTree
# Monta e salva as cenas: caminhos, inimigo, ajudante, nave, chefe, o roteiro
# da fase (usa os caminhos e o chefe) e a fase de demonstração.
# godot --headless --path . -s res://tools/build_scenes.gd
# Rode make_resources.gd antes. Este script sobrescreve as cenas e o roteiro.


func ngon(n: int, rx: float, ry: float = -1.0, rot := PI / 2.0) -> PackedVector2Array:
	if ry < 0.0:
		ry = rx
	var pts := PackedVector2Array()
	for i in n:
		var a := rot + TAU * i / n
		pts.append(Vector2(cos(a) * rx, sin(a) * ry))
	return pts


func poly(parent: Node, node_name: String, pts: PackedVector2Array, color: Color) -> Polygon2D:
	var p := Polygon2D.new()
	p.name = node_name
	p.polygon = pts
	p.color = color
	parent.add_child(p)
	return p


## Referência ao script sem compilar (o da fase usa o autoload Sfx, que não
## existe quando este gerador roda com -s).
func script_ref(path: String, base: String) -> GDScript:
	var g := GDScript.new()
	g.source_code = "extends " + base
	g.reload()
	g.take_over_path(path)
	return g


func node(parent: Node, n: Node, node_name: String, script_path: String = "") -> Node:
	n.name = node_name
	if script_path != "":
		n.set_script(load(script_path))
	if parent:
		parent.add_child(n)
	return n


func own(n: Node, root: Node) -> void:
	for c in n.get_children():
		c.owner = root
		# Não entra em cenas instanciadas (elas guardam os próprios filhos).
		if c.scene_file_path == "":
			own(c, root)


func save(root: Node, path: String) -> void:
	own(root, root)
	var ps := PackedScene.new()
	var err := ps.pack(root)
	if err == OK:
		err = ResourceSaver.save(ps, path)
	print(path, ": ", error_string(err))
	ps.take_over_path(path)
	root.free()


# --- Caminhos (Path2D). (0, 0) = ponto de entrada no alto da tela; y cresce para baixo. ---

func path_scene(file: String, pts: PackedVector2Array) -> void:
	var p := Path2D.new()
	p.name = file.to_pascal_case()
	var c := Curve2D.new()
	c.bake_interval = 4.0
	for q in pts:
		c.add_point(q)
	p.curve = c
	save(p, "res://stage/paths/" + file + ".tscn")


func build_paths() -> void:
	path_scene("straight", PackedVector2Array([Vector2.ZERO, Vector2(0, 720)]))
	var s := PackedVector2Array()
	for i in 37:
		var y := i * 20.0
		s.append(Vector2(70.0 * sin(y / 110.0), y))
	path_scene("s_curve", s)
	# Desce, faz a curva e volta para cima.
	path_scene("swoop", PackedVector2Array([Vector2(0, 0), Vector2(0, 120), Vector2(8, 160), Vector2(30, 185),
		Vector2(60, 190), Vector2(90, 175), Vector2(110, 140), Vector2(120, 90), Vector2(125, 20), Vector2(130, -80)]))
	# Curto: quem para (STOP) fica no fim dele.
	path_scene("dive", PackedVector2Array([Vector2(0, 0), Vector2(0, 50), Vector2(0, 100)]))
	# Desce, dá uma volta completa e continua descendo.
	var l := PackedVector2Array([Vector2(0, 0)])
	for i in 25:
		var a := PI - TAU * i / 24.0
		l.append(Vector2(45, 150) + Vector2(cos(a), sin(a)) * 45.0)
	l.append(Vector2(0, 720))
	path_scene("loop", l)
	path_scene("diagonal", PackedVector2Array([Vector2(0, 0), Vector2(150, 200), Vector2(330, 720)]))


# --- Inimigo ---

func build_enemy() -> void:
	var e := node(null, Node2D.new(), "EnemyShip", "res://enemies/enemy_ship.gd") as Node2D
	e.add_to_group(&"shmup_enemy", true)
	var body := poly(e, "Body", ngon(3, 10), Color(0.6, 0.4, 0.8))
	poly(body, "Core", ngon(3, 4), Color(1, 1, 1, 0.3))
	poly(body, "Barrel", PackedVector2Array([Vector2(-2, 0), Vector2(2, 0), Vector2(2, 13), Vector2(-2, 13)]), Color(0.15, 0.15, 0.2))
	node(e, PatternEmitter.new(), "Emitter")
	var flash := node(e, FlashOnHit.new(), "Flash") as FlashOnHit
	flash.target = body
	save(e, "res://enemies/enemy_ship.tscn")


# --- Ajudante e nave ---

func build_wingman() -> void:
	var w := node(null, Node2D.new(), "Wingman", "res://wingman/wingman.gd") as Wingman
	var gun := node(w, ShipGun.new(), "Gun") as ShipGun
	gun.weapon = load("res://weapons/helper_shot.tres")
	gun.position = Vector2(0, -4)
	w.gun = gun
	save(w, "res://wingman/wingman.tscn")


func build_ship() -> void:
	var s := node(null, Node2D.new(), "Ship", "res://ship/ship.gd") as Ship
	s.add_to_group(&"shmup_player", true)
	# O corpo fica atrás do _draw da nave (que desenha o ponto de colisão por cima).
	var body := node(s, Node2D.new(), "Body") as Node2D
	body.show_behind_parent = true
	poly(body, "Wings", PackedVector2Array([Vector2(-10, 7), Vector2(0, -3), Vector2(10, 7), Vector2(0, 3)]), Color(0.3, 0.5, 0.85))
	poly(body, "Hull", PackedVector2Array([Vector2(0, -11), Vector2(4, 3), Vector2(0, 7), Vector2(-4, 3)]), Color(0.78, 0.86, 1.0))
	poly(body, "Cockpit", PackedVector2Array([Vector2(0, -5), Vector2(1.8, 0), Vector2(0, 2), Vector2(-1.8, 0)]), Color(0.2, 0.85, 1.0))
	var gun := node(s, ShipGun.new(), "Gun") as ShipGun
	gun.position = Vector2(0, -10)
	s.gun = gun
	s.weapon = load("res://weapons/spread.tres")
	s.wingman_scene = load("res://wingman/wingman.tscn")
	save(s, "res://ship/ship.tscn")


# --- Chefe ---

func boss_part(boss: Node, node_name: String, pos: Vector2) -> void:
	var p := node(boss, Node2D.new(), node_name, "res://boss/boss_part.gd") as BossPart
	p.add_to_group(&"shmup_enemy", true)
	p.position = pos
	var side := signf(pos.x)
	var v := poly(p, "Visual", PackedVector2Array([Vector2(-8, -10), Vector2(8, -10), Vector2(10 * side, 6),
		Vector2(3, 14), Vector2(-3, 14), Vector2(-10 * side, 6)]), Color(0.55, 0.5, 0.65))
	poly(v, "Light", ngon(6, 3.5), Color(1, 0.75, 0.3))
	var em := node(p, PatternEmitter.new(), "Emitter") as PatternEmitter
	em.position = Vector2(0, 12)
	var list: Array[BulletPattern] = [load("res://patterns/part_aimed.tres")]
	em.patterns = list
	var flash := node(p, FlashOnHit.new(), "Flash") as FlashOnHit
	flash.target = v
	p.emitter = em
	p.flash = flash
	p.visual = v
	p.hp = 50
	p.hit_radius = 10.0


func build_boss() -> void:
	var b := node(null, Node2D.new(), "Boss", "res://boss/boss_ship.gd") as BossShip
	b.add_to_group(&"shmup_enemy", true)
	b.data = load("res://boss/boss.tres")
	var body := node(b, Node2D.new(), "Body") as Node2D
	poly(body, "Hull", ngon(6, 34, 22, 0.0), Color(0.4, 0.33, 0.5))
	poly(body, "Plate", ngon(6, 24, 14, 0.0), Color(0.5, 0.42, 0.6))
	poly(body, "Ring", ngon(12, 11), Color(0.2, 0.15, 0.25))
	poly(body, "Core", ngon(12, 7), Color(0.95, 0.3, 0.45))
	var em := node(b, PatternEmitter.new(), "BodyEmitter") as PatternEmitter
	em.position = Vector2(0, 6)
	var flash := node(b, FlashOnHit.new(), "Flash") as FlashOnHit
	flash.target = body
	boss_part(b, "PartLeft", Vector2(-44, 6))
	boss_part(b, "PartRight", Vector2(44, 6))
	b.body_emitter = em
	b.flash = flash
	save(b, "res://boss/boss.tscn")


# --- Roteiro da fase (linha do tempo) ---

func ev(time: float, enemy_name: String, path_name: String, across: float, count := 1, delay := 0.35,
		step := Vector2.ZERO, mirror := false, drop: String = "") -> StageEvent:
	var f := Formation.new()
	f.enemy = load("res://enemies/" + enemy_name + ".tres")
	if path_name != "":
		f.path = load("res://stage/paths/" + path_name + ".tscn")
	f.count = count
	f.delay = delay
	f.offset_step = step
	var e := StageEvent.new()
	e.time = time
	e.formation = f
	e.across = across
	e.mirror = mirror
	if drop != "":
		e.drop = load("res://items/" + drop + ".tres")
	return e


func make_stage() -> void:
	var s := StageScript.new()
	s.title = "Fase de teste"
	var list: Array[StageEvent] = [
		ev(1.5, "zako", "straight", 0.3, 5, 0.3),
		ev(3.5, "zako", "straight", 0.7, 5, 0.3),
		ev(5.5, "carrier", "straight", 0.5),
		ev(8.0, "aimer", "s_curve", 0.25, 6, 0.4),
		ev(11.0, "aimer", "s_curve", 0.75, 6, 0.4, Vector2.ZERO, true),
		ev(14.0, "stopper", "dive", 0.5, 3, 0.0, Vector2(80, 0)),
		ev(17.0, "turret", "", 0.5, 3, 0.0, Vector2(80, 0)),
		ev(19.0, "carrier", "straight", 0.2, 1, 0.0, Vector2.ZERO, false, "weapon"),
		ev(21.0, "zako", "swoop", 0.15, 7, 0.25),
		ev(23.0, "zako", "swoop", 0.85, 7, 0.25, Vector2.ZERO, true),
		ev(26.0, "stopper_circle", "dive", 0.5, 2, 0.0, Vector2(120, 0)),
		ev(29.0, "turret", "", 0.25, 2, 0.0, Vector2(0, -50)),
		ev(29.0, "turret", "", 0.75, 2, 0.0, Vector2(0, -50)),
		ev(31.0, "carrier", "straight", 0.8, 1, 0.0, Vector2.ZERO, false, "wingman"),
		ev(33.0, "aimer", "loop", 0.5, 8, 0.3),
		ev(37.0, "waver", "straight", 0.5, 5, 0.0, Vector2(45, -10)),
		ev(40.0, "stopper_spiral", "dive", 0.5),
		ev(42.0, "carrier", "straight", 0.3, 1, 0.0, Vector2.ZERO, false, "wingman"),
		ev(44.0, "zako", "diagonal", 0.02, 6, 0.2),
		ev(44.5, "zako", "diagonal", 0.98, 6, 0.2, Vector2.ZERO, true),
		ev(47.0, "carrier", "straight", 0.6, 1, 0.0, Vector2.ZERO, false, "bomb"),
	]
	s.events = list
	s.boss_time = 52.0
	s.boss_scene = load("res://boss/boss.tscn")
	var err := ResourceSaver.save(s, "res://stage/demo_stage_script.tres")
	print("res://stage/demo_stage_script.tres: ", error_string(err))
	s.take_over_path("res://stage/demo_stage_script.tres")


# --- Fase de demonstração ---

func layer(parent: Node, node_name: String, kind: ScrollLayer.Kind, speed: float, color: Color, density: int, seed_value: int) -> void:
	var l := node(parent, ScrollLayer.new(), node_name) as ScrollLayer
	l.kind = kind
	l.speed = speed
	l.color = color
	l.density = density
	l.seed_value = seed_value


func build_level() -> void:
	var root := node(null, Node2D.new(), "DemoStage") as Node2D
	var pf := node(root, Playfield.new(), "Playfield") as Playfield
	var K := ScrollLayer.Kind
	# Paralaxe: do fundo (lento) para a frente (rápido).
	layer(pf, "FarStars", K.STARS, 10.0, Color(0.5, 0.55, 0.8), 50, 1)
	layer(pf, "Nebula", K.NEBULA, 18.0, Color(0.45, 0.25, 0.6), 6, 2)
	layer(pf, "Stars", K.STARS, 30.0, Color(0.8, 0.85, 1.0), 30, 3)
	layer(pf, "Hull", K.HULL, 45.0, Color(0.13, 0.14, 0.2), 7, 4)
	layer(pf, "Streaks", K.STREAKS, 160.0, Color(0.6, 0.7, 1.0), 10, 5)
	var paths := node(pf, Node2D.new(), "Paths") as Node2D
	node(pf, Node2D.new(), "Items")
	var enemies := node(pf, Node2D.new(), "Enemies") as Node2D
	node(pf, Node2D.new(), "Bosses")
	var pshots := node(pf, ShotPool.new(), "PlayerShots") as ShotPool
	pshots.target_group = &"shmup_enemy"
	pshots.graze_enabled = false
	pshots.capacity = 400
	var ship := (load("res://ship/ship.tscn") as PackedScene).instantiate(PackedScene.GEN_EDIT_STATE_INSTANCE) as Ship
	pf.add_child(ship)
	ship.pool = pshots
	node(pf, Explosions.new(), "Explosions")
	# Tiros inimigos por cima de tudo: nunca ficam escondidos.
	var eshots := node(pf, ShotPool.new(), "EnemyShots") as ShotPool
	eshots.target_group = &"shmup_player"
	node(pf, HitboxOverlay.new(), "HitboxOverlay")

	var dir := node(root, StageDirector.new(), "Director") as StageDirector
	dir.stage = load("res://stage/demo_stage_script.tres")
	dir.playfield = pf
	dir.enemy_scene = load("res://enemies/enemy_ship.tscn")
	dir.enemies_parent = enemies
	dir.paths_parent = paths
	dir.pool = eshots
	dir.target = ship
	var score := node(root, ScoreBoard.new(), "Score") as ScoreBoard
	var shaker := node(root, ScreenShaker.new(), "Shaker") as ScreenShaker
	shaker.target = pf
	node(root, SlowMotion.new(), "SlowMotion")
	var ui := node(root, CanvasLayer.new(), "UI") as CanvasLayer
	var hud := node(ui, ShmupHud.new(), "Hud") as ShmupHud
	hud.size = Vector2(640, 360)
	hud.playfield = pf
	hud.ship = ship
	hud.score = score
	hud.director = dir
	var res := node(ui, ResultScreen.new(), "Result") as ResultScreen
	res.size = Vector2(640, 360)
	root.set_script(script_ref("res://level/demo_stage.gd", "Node2D"))
	save(root, "res://level/demo_stage.tscn")


func _init() -> void:
	build_paths()
	build_enemy()
	build_wingman()
	build_ship()
	build_boss()
	make_stage()
	build_level()
	quit()
