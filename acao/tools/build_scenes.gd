extends SceneTree
# Monta e salva as cenas: jogador, inimigo, item e a arena de teste.
# godot --headless --path . -s res://tools/build_scenes.gd
# Rode make_resources.gd antes. Este script sobrescreve as cenas.
# Camadas: 1 mundo, 2 jogador, 3 inimigo.

const L_WORLD := 1
const L_PLAYER := 2
const L_ENEMY := 4


func circle_pts(c: Vector2, rx: float, ry: float = -1.0, n: int = 16) -> PackedVector2Array:
	if ry < 0.0:
		ry = rx
	var pts := PackedVector2Array()
	for i in n:
		var a := TAU * i / n
		pts.append(c + Vector2(cos(a) * rx, sin(a) * ry))
	return pts


func rect_pts(x: float, y: float, w: float, h: float) -> PackedVector2Array:
	return PackedVector2Array([Vector2(x, y), Vector2(x + w, y), Vector2(x + w, y + h), Vector2(x, y + h)])


func poly(parent: Node, node_name: String, pts: PackedVector2Array, color: Color) -> Polygon2D:
	var p := Polygon2D.new()
	p.name = node_name
	p.polygon = pts
	p.color = color
	parent.add_child(p)
	return p


func node(parent: Node, n: Node, node_name: String, script_path: String = "") -> Node:
	n.name = node_name
	if script_path != "":
		n.set_script(load(script_path))
	parent.add_child(n)
	return n


func circle_shape(parent: Node, r: float) -> void:
	var c := CollisionShape2D.new()
	c.name = "Shape"
	var s := CircleShape2D.new()
	s.radius = r
	c.shape = s
	parent.add_child(c)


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
	root.free()


func build_player() -> void:
	var p := CharacterBody2D.new()
	p.name = "Player"
	p.set_script(load("res://player/player.gd"))
	p.motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
	p.collision_layer = L_PLAYER
	p.collision_mask = L_WORLD
	circle_shape(p, 6)
	poly(p, "Shadow", circle_pts(Vector2(0, 6), 7, 2.5, 12), Color(0, 0, 0, 0.35))
	var body := node(p, Node2D.new(), "Body") as Node2D
	poly(body, "Outline", circle_pts(Vector2.ZERO, 8), Color(0.05, 0.1, 0.12))
	poly(body, "Suit", circle_pts(Vector2.ZERO, 7), Color(0.3, 0.75, 0.85))
	poly(body, "Visor", circle_pts(Vector2(0, -2), 4.5, 3, 12), Color(0.12, 0.2, 0.3))
	poly(body, "Shine", circle_pts(Vector2(-1.5, -3), 1.5, 1, 8), Color(0.7, 0.95, 1))
	var barrel := node(p, Node2D.new(), "Barrel") as Node2D
	poly(barrel, "GunBack", rect_pts(3, -2.5, 12, 5), Color(0.05, 0.05, 0.08))
	poly(barrel, "GunFront", rect_pts(4, -1.5, 10, 3), Color(0.55, 0.55, 0.62))
	var gun := node(barrel, Node2D.new(), "Gun", "res://weapons/gun.gd") as Node2D
	gun.position = Vector2(15, 0)
	gun.set("weapons", [load("res://weapons/pistol.tres"), load("res://weapons/shotgun.tres"),
		load("res://weapons/machine_gun.tres"), load("res://weapons/piercer.tres")] as Array[WeaponData])
	gun.set("hit_mask", L_WORLD | L_ENEMY)
	var health := node(p, Node.new(), "Health", "res://health/health.gd")
	health.set("max_health", 5)
	save(p, "res://player/player.tscn")


func build_enemy() -> void:
	var e := CharacterBody2D.new()
	e.name = "Enemy"
	e.set_script(load("res://enemies/enemy.gd"))
	e.set("data", load("res://enemies/runner.tres"))
	e.motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
	e.collision_layer = L_ENEMY
	e.collision_mask = L_WORLD | L_ENEMY
	circle_shape(e, 7)
	poly(e, "Shadow", circle_pts(Vector2(0, 6), 7, 2.5, 12), Color(0, 0, 0, 0.35))
	poly(e, "Outline", circle_pts(Vector2.ZERO, 8), Color(0.08, 0.04, 0.06))
	poly(e, "Body", circle_pts(Vector2.ZERO, 7), Color(0.9, 0.3, 0.35))
	node(e, Node2D.new(), "Gun", "res://weapons/gun.gd")
	node(e, Node.new(), "Health", "res://health/health.gd")
	var flash := node(e, Node.new(), "HitFlash", "res://hit_flash/hit_flash.gd")
	flash.set("target", e.get_node("Body"))
	flash.set("duration", 0.1)
	save(e, "res://enemies/enemy.tscn")


func build_pickup() -> void:
	var p := Node2D.new()
	p.name = "Pickup"
	p.set_script(load("res://pickups/pickup.gd"))
	p.set("data", load("res://pickups/coin.tres"))
	save(p, "res://pickups/pickup.tscn")


func instance(parent: Node, path: String, node_name: String) -> Node:
	var n := (load(path) as PackedScene).instantiate()
	n.name = node_name
	parent.add_child(n)
	return n


func build_level() -> void:
	var lvl := Node2D.new()
	lvl.name = "TestArena"
	lvl.set_script(load("res://level/level.gd"))
	lvl.set("pickup_scene", load("res://pickups/pickup.tscn"))
	lvl.set("coin", load("res://pickups/coin.tres"))
	lvl.set("powerups", [load("res://pickups/speed.tres"), load("res://pickups/triple.tres"),
		load("res://pickups/heal.tres")] as Array[PickupData])

	var arena := node(lvl, Node2D.new(), "Arena", "res://arena/arena.gd") as Node2D
	arena.set("size", Vector2(960, 640))
	arena.set("pillars", [Rect2(208, 160, 48, 48), Rect2(704, 160, 48, 48), Rect2(208, 432, 48, 48),
		Rect2(704, 432, 48, 48), Rect2(440, 112, 80, 24), Rect2(440, 504, 80, 24)] as Array[Rect2])

	var spawner := node(lvl, Node2D.new(), "WaveSpawner", "res://waves/wave_spawner.gd")
	spawner.set("wave_set", load("res://waves/waves.tres"))
	spawner.set("enemy_scene", load("res://enemies/enemy.tscn"))
	var pickups := node(lvl, Node2D.new(), "Pickups")
	var enemies := node(lvl, Node2D.new(), "Enemies")
	var player := instance(lvl, "res://player/player.tscn", "Player") as Node2D
	player.position = Vector2(480, 320)
	var pool := node(lvl, Node2D.new(), "BulletPool", "res://bullets/bullet_pool.gd")
	node(lvl, Node2D.new(), "Effects", "res://fx/effects.gd")
	var cross := node(lvl, Node2D.new(), "Crosshair", "res://crosshair/crosshair.gd")
	cross.set("source", player)
	var cam := node(lvl, Camera2D.new(), "AimCamera", "res://camera/aim_camera.gd") as Camera2D
	cam.set("target", player)
	cam.position = player.position
	node(lvl, Node.new(), "HitStop", "res://hit_stop/hit_stop.gd")
	var hud := node(lvl, CanvasLayer.new(), "HUD", "res://level/hud.gd")
	var menu := node(hud, Control.new(), "UpgradeMenu", "res://upgrades/upgrade_menu.gd")
	menu.set("upgrades", [load("res://upgrades/damage.tres"), load("res://upgrades/speed.tres"),
		load("res://upgrades/health.tres")] as Array[UpgradeData])

	spawner.set("target", player)
	spawner.set("pool", pool)
	spawner.set("enemies_parent", enemies)
	pickups.z_index = -1
	save(lvl, "res://level/test_arena.tscn")


func _init() -> void:
	build_player()
	build_enemy()
	build_pickup()
	build_level()
	quit()
