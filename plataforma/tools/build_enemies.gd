extends SceneTree
# Gera projectile.tscn, enemy_shooter.tscn e boss.tscn.
# godot --headless --path . -s res://tools/build_enemies.gd

const MUNDO := 1
const JOGADOR := 2
const INIMIGO := 8


func add(parent: Node, child: Node, root: Node, n: String) -> Node:
	child.name = n
	parent.add_child(child)
	child.owner = root
	return child


func poly(parent: Node, root: Node, n: String, color: Color, pts: Array) -> Polygon2D:
	var p := Polygon2D.new()
	p.color = color
	var v := PackedVector2Array()
	for i in range(0, pts.size(), 2):  # lista x, y, x, y... vira pontos
		v.append(Vector2(pts[i], pts[i + 1]))
	p.polygon = v
	return add(parent, p, root, n) as Polygon2D


func rect_shape(parent: Node, root: Node, n: String, size: Vector2, pos: Vector2) -> void:
	var cs := CollisionShape2D.new()
	var r := RectangleShape2D.new()
	r.size = size
	cs.shape = r
	cs.position = pos
	add(parent, cs, root, n)


func save(root: Node, path: String) -> void:
	var ps := PackedScene.new()
	ps.pack(root)
	print(path, " -> ", error_string(ResourceSaver.save(ps, path)))
	root.free()


func build_projectile() -> void:
	var a := Area2D.new()
	a.name = "Projectile"
	a.set_script(load("res://projectile/projectile.gd"))
	a.collision_layer = 0
	a.collision_mask = MUNDO | JOGADOR
	var cs := CollisionShape2D.new()
	var c := CircleShape2D.new()
	c.radius = 5.0
	cs.shape = c
	add(a, cs, a, "CollisionShape2D")
	save(a, "res://projectile/projectile.tscn")


func build_shooter() -> void:
	var e := CharacterBody2D.new()
	e.name = "EnemyShooter"
	e.set_script(load("res://enemy_shooter/enemy_shooter.gd"))
	e.collision_layer = INIMIGO
	e.collision_mask = 5
	var v := add(e, Node2D.new(), e, "Visual")
	# desenho olhando para a esquerda: base, corpo e cano
	poly(v, e, "Base", Color(0.35, 0.25, 0.45), [-14, 0, -12, -6, 12, -6, 14, 0])
	poly(v, e, "Body", Color(0.6, 0.35, 0.8), [-11, -6, -11, -22, -6, -28, 6, -28, 11, -22, 11, -6])
	poly(v, e, "Cannon", Color(0.3, 0.25, 0.35), [-22, -20, -22, -14, -6, -14, -6, -20])
	poly(v, e, "Eye", Color(1, 0.9, 0.3), [-4, -24, 2, -24, 2, -19, -4, -19])
	var m := add(v, Marker2D.new(), e, "Muzzle") as Marker2D
	m.position = Vector2(-24, -17)
	rect_shape(e, e, "CollisionShape2D", Vector2(22, 28), Vector2(0, -14))
	var hb := Area2D.new()
	hb.collision_layer = 0
	hb.collision_mask = JOGADOR
	add(e, hb, e, "Hitbox")
	rect_shape(hb, e, "CollisionShape2D", Vector2(24, 32), Vector2(0, -15))
	e.set("projectile_scene", load("res://projectile/projectile.tscn"))
	save(e, "res://enemy_shooter/enemy_shooter.tscn")


func build_boss() -> void:
	var b := CharacterBody2D.new()
	b.name = "Boss"
	b.set_script(load("res://boss/boss.gd"))
	b.collision_layer = INIMIGO
	b.collision_mask = MUNDO
	var v := add(b, Node2D.new(), b, "Visual")
	poly(v, b, "Body", Color(0.75, 0.25, 0.3), [-30, 0, -32, -40, -22, -64, 22, -64, 32, -40, 30, 0])
	poly(v, b, "Belly", Color(0.95, 0.6, 0.5), [-16, 0, -18, -26, 18, -26, 16, 0])
	poly(v, b, "Crown", Color(1, 0.85, 0.25), [-18, -64, -20, -78, -10, -70, 0, -82, 10, -70, 20, -78, 18, -64])
	poly(v, b, "EyeL", Color.WHITE, [-20, -50, -8, -50, -8, -40, -20, -40])
	poly(v, b, "EyeR", Color.WHITE, [2, -50, 14, -50, 14, -40, 2, -40])
	poly(v, b, "PupilL", Color(0.1, 0.05, 0.1), [-20, -48, -14, -48, -14, -42, -20, -42])
	poly(v, b, "PupilR", Color(0.1, 0.05, 0.1), [2, -48, 8, -48, 8, -42, 2, -42])
	rect_shape(b, b, "CollisionShape2D", Vector2(56, 62), Vector2(0, -31))
	var hb := Area2D.new()
	hb.collision_layer = 0
	hb.collision_mask = JOGADOR
	add(b, hb, b, "Hitbox")
	rect_shape(hb, b, "CollisionShape2D", Vector2(60, 70), Vector2(0, -35))
	b.set("projectile_scene", load("res://projectile/projectile.tscn"))
	save(b, "res://boss/boss.tscn")


func _init() -> void:
	build_projectile()
	build_shooter()
	build_boss()
	quit()
