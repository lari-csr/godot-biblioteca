extends SceneTree
# Monta e salva as cenas dos objetos (jogador, inimigos, caixa, porta...).
# Tudo com Polygon2D e formas simples; depois dá para editar no editor.
# godot --headless --path . -s res://tools/build_scenes.gd
# Camadas: 1 mundo, 2 jogador, 3 inimigo, 4 caixa, 5 ataque_jogador, 6 ataque_inimigo, 7 interagir, 8 aliado.

const L_WORLD := 1
const L_PLAYER := 2
const L_ENEMY := 4
const L_CRATE := 8
const L_PATTACK := 16
const L_EATTACK := 32
const L_INTERACT := 64
const L_ALLY := 128

const COIN := preload("res://pickup/items/coin.tres")
const HEART := preload("res://pickup/items/heart.tres")
const POISON := preload("res://status_effects/effects/poison.tres")


# --- Ajudantes de forma ---

func circle_pts(c: Vector2, rx: float, ry: float = -1.0, n: int = 14) -> PackedVector2Array:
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


func node2d(parent: Node, node_name: String, pos: Vector2 = Vector2.ZERO) -> Node2D:
	var n := Node2D.new()
	n.name = node_name
	n.position = pos
	parent.add_child(n)
	return n


func shape(parent: Node, s: Shape2D, pos: Vector2 = Vector2.ZERO) -> CollisionShape2D:
	var c := CollisionShape2D.new()
	c.name = "Shape"
	c.shape = s
	c.position = pos
	parent.add_child(c)
	return c


func circle(r: float) -> CircleShape2D:
	var s := CircleShape2D.new()
	s.radius = r
	return s


func box(w: float, h: float) -> RectangleShape2D:
	var s := RectangleShape2D.new()
	s.size = Vector2(w, h)
	return s


func area(parent: Node, node_name: String, script_path: String, layer: int, mask: int) -> Area2D:
	var a := Area2D.new()
	a.name = node_name
	if script_path != "":
		a.set_script(load(script_path))
	a.collision_layer = layer
	a.collision_mask = mask
	parent.add_child(a)
	return a


func unshaded() -> CanvasItemMaterial:
	var m := CanvasItemMaterial.new()
	m.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	return m


func small_label(parent: Node, node_name: String, pos: Vector2, text: String, size: int = 8, color: Color = Color.WHITE) -> Label:
	var l := Label.new()
	l.name = node_name
	l.text = text
	var ls := LabelSettings.new()
	ls.font_size = size
	ls.font_color = color
	ls.outline_size = 3
	ls.outline_color = Color.BLACK
	l.label_settings = ls
	l.position = pos
	l.size = Vector2(-pos.x * 2.0, 12)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.z_index = 40
	l.material = unshaded()
	parent.add_child(l)
	return l


func light_texture() -> GradientTexture2D:
	var g := Gradient.new()
	g.set_color(0, Color.WHITE)
	g.set_color(1, Color(1, 1, 1, 0))
	g.add_point(0.45, Color(1, 1, 1, 0.55))
	var t := GradientTexture2D.new()
	t.gradient = g
	t.fill = GradientTexture2D.FILL_RADIAL
	t.fill_from = Vector2(0.5, 0.5)
	t.fill_to = Vector2(1.0, 0.5)
	t.width = 128
	t.height = 128
	return t


## Nó com script (componente sem forma).
func comp(parent: Node, node_name: String, script_path: String, base: Node = null) -> Node:
	var n := base if base else Node.new()
	n.name = node_name
	n.set_script(load(script_path))
	parent.add_child(n)
	return n


## Ícones de status acima da cabeça, pintando o corpo.
func status_node(parent: Node, health: Node, body: Node, y: float = -28.0) -> Node2D:
	var s := comp(parent, "StatusEffects", "res://status_effects/status_effects.gd", Node2D.new()) as Node2D
	s.position = Vector2(0, y)
	s.set("health", health)
	s.set("tint_target", body)
	return s


func shadow(parent: Node, rx: float) -> void:
	poly(parent, "Shadow", circle_pts(Vector2.ZERO, rx, rx * 0.4, 12), Color(0, 0, 0, 0.3))


func own(node: Node, root: Node) -> void:
	for c in node.get_children():
		c.owner = root
		own(c, root)


func save(root: Node, path: String) -> void:
	own(root, root)
	var ps := PackedScene.new()
	var err := ps.pack(root)
	if err == OK:
		err = ResourceSaver.save(ps, path)
	print(path, ": ", error_string(err))
	root.free()


# --- Cenas ---

func build_player() -> void:
	var p := CharacterBody2D.new()
	p.name = "Player"
	p.set_script(load("res://player/player.gd"))
	p.motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
	p.collision_layer = L_PLAYER
	p.collision_mask = L_WORLD | L_CRATE
	shape(p, circle(5), Vector2(0, -4))
	shadow(p, 6)
	var facing := node2d(p, "Facing", Vector2(0, -5))
	poly(facing, "Arrow", PackedVector2Array([Vector2(10, -3), Vector2(14, 0), Vector2(10, 3)]), Color(1, 0.95, 0.55, 0.9))
	var body := node2d(p, "Body")
	poly(body, "FootL", rect_pts(-4, -2.5, 3, 2.5), Color(0.3, 0.2, 0.15))
	poly(body, "FootR", rect_pts(1, -2.5, 3, 2.5), Color(0.3, 0.2, 0.15))
	poly(body, "Torso", PackedVector2Array([Vector2(-4, -11), Vector2(4, -11), Vector2(5.5, -8), Vector2(5, -2), Vector2(-5, -2), Vector2(-5.5, -8)]), Color(0.25, 0.62, 0.42))
	poly(body, "Belt", rect_pts(-5, -5, 10, 1.5), Color(0.45, 0.3, 0.18))
	poly(body, "Head", circle_pts(Vector2(0, -14.5), 5, 4.7), Color(0.98, 0.82, 0.66))
	poly(body, "Hair", PackedVector2Array([Vector2(-5, -14), Vector2(-4.5, -17), Vector2(-2, -19.2), Vector2(2, -19.2), Vector2(4.5, -17), Vector2(5, -14), Vector2(3, -16), Vector2(-3, -16)]), Color(0.45, 0.27, 0.15))
	var eyes := node2d(body, "Eyes")
	poly(eyes, "EyeL", rect_pts(-2.5, -14.5, 1, 2), Color(0.1, 0.1, 0.15))
	poly(eyes, "EyeR", rect_pts(1.5, -14.5, 1, 2), Color(0.1, 0.1, 0.15))

	var sword := area(p, "Sword", "res://hitbox/hitbox.gd", L_PATTACK, 0)
	sword.position = Vector2(0, -6)
	sword.set("damage", 1)
	sword.set("knockback", 170.0)
	sword.set("once_per_attack", true)
	sword.set("origin", p)
	sword.set("attacker", p)
	shape(sword, box(16, 22), Vector2(11, 0))
	var arc := PackedVector2Array()
	for i in 9:
		arc.append(Vector2.RIGHT.rotated(deg_to_rad(-75 + 150.0 * i / 8)) * 18.0)
	for i in 9:
		arc.append(Vector2.RIGHT.rotated(deg_to_rad(75 - 150.0 * i / 8)) * 10.0)
	var slash := poly(sword, "Slash", arc, Color(1, 1, 0.85, 0.85))
	slash.material = unshaded()

	var hurt := area(p, "Hurtbox", "res://hitbox/hurtbox.gd", 0, L_EATTACK)
	shape(hurt, circle(6), Vector2(0, -7))
	var reach := area(p, "InteractArea", "", 0, L_INTERACT)
	shape(reach, circle(16), Vector2(0, -6))
	var health := Node.new()
	health.name = "Health"
	health.set_script(load("res://health/health.gd"))
	health.set("max_health", 5)
	p.add_child(health)
	comp(p, "Stamina", "res://stamina/stamina.gd")
	status_node(p, health, body, -42.0)
	var skills := comp(p, "SkillSet", "res://skills/skill_set.gd")
	skills.set("skills", [load("res://skills/data/spin.tres"), load("res://skills/data/dash.tres"),
		load("res://skills/data/fireball.tres")] as Array[SkillData])
	var spin := area(p, "SpinHit", "res://hitbox/hitbox.gd", L_PATTACK, 0)
	spin.position = Vector2(0, -6)
	spin.set("knockback", 220.0)
	spin.set("once_per_attack", true)
	spin.set("origin", p)
	shape(spin, circle(22))
	var dash := area(p, "DashHit", "res://hitbox/hitbox.gd", L_PATTACK, 0)
	dash.position = Vector2(0, -6)
	dash.set("knockback", 200.0)
	dash.set("once_per_attack", true)
	dash.set("origin", p)
	shape(dash, circle(10))
	p.set("fireball_scene", load("res://projectile/fireball.tscn"))
	var light := PointLight2D.new()
	light.name = "Light"
	light.texture = light_texture()
	light.texture_scale = 1.4
	light.energy = 0.9
	light.color = Color(1, 0.9, 0.75)
	light.shadow_enabled = true
	light.shadow_filter = PointLight2D.SHADOW_FILTER_PCF5
	light.position = Vector2(0, -6)
	p.add_child(light)
	small_label(p, "StateLabel", Vector2(-40, -34), "parado", 8, Color(0.8, 1, 0.85))
	save(p, "res://player/player.tscn")


## kind: "" normal, "guard" furtivo, "coward" foge, "poison" envenena.
func build_enemy(shooter: bool, kind: String = "") -> void:
	var e := CharacterBody2D.new()
	e.name = "Shooter" if shooter else ("Enemy" if kind == "" else kind.capitalize())
	e.set_script(load("res://enemy/enemy.gd"))
	e.motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
	e.collision_layer = L_ENEMY
	e.collision_mask = L_WORLD | L_CRATE
	shape(e, circle(5), Vector2(0, -4))
	shadow(e, 7)
	var body := node2d(e, "Body")
	var col := Color(0.55, 0.35, 0.8) if shooter else Color(0.85, 0.3, 0.35)
	match kind:
		"guard": col = Color(0.35, 0.45, 0.75)
		"coward": col = Color(0.9, 0.7, 0.3)
		"poison": col = Color(0.4, 0.75, 0.3)
	var blob := PackedVector2Array()
	for i in 13:
		var a := PI + PI * i / 12.0
		blob.append(Vector2(cos(a) * 7.0, -5 + sin(a) * 8.0))
	blob.append(Vector2(7, 0))
	blob.append(Vector2(-7, 0))
	poly(body, "Blob", blob, col)
	poly(body, "Shine", circle_pts(Vector2(-3, -9), 1.5, 1.2, 8), col.lightened(0.45))
	if kind == "guard":
		poly(body, "Helmet", PackedVector2Array([Vector2(-6, -9), Vector2(-5, -13), Vector2(0, -14.5), Vector2(5, -13), Vector2(6, -9)]), Color(0.65, 0.65, 0.7))
	if shooter:
		poly(body, "Horn", PackedVector2Array([Vector2(-2, -12.5), Vector2(0, -17), Vector2(2, -12.5)]), col.darkened(0.3))
	var eyes := node2d(body, "Eyes")
	poly(eyes, "EyeL", circle_pts(Vector2(-2.5, -6), 1.8, 2.2, 8), Color.WHITE)
	poly(eyes, "EyeR", circle_pts(Vector2(2.5, -6), 1.8, 2.2, 8), Color.WHITE)
	poly(eyes, "PupilL", rect_pts(-3, -6.5, 1.2, 1.8), Color(0.1, 0.05, 0.1))
	poly(eyes, "PupilR", rect_pts(2, -6.5, 1.2, 1.8), Color(0.1, 0.05, 0.1))

	var hurt := area(e, "Hurtbox", "res://hitbox/hurtbox.gd", 0, L_PATTACK)
	shape(hurt, circle(8), Vector2(0, -6))
	var touch := area(e, "Hitbox", "res://hitbox/hitbox.gd", L_EATTACK, 0)
	touch.set("knockback", 180.0)
	touch.set("origin", e)
	touch.set("attacker", e)
	if kind == "poison":
		touch.set("effect", POISON)
	shape(touch, circle(6), Vector2(0, -5))
	var health := Node.new()
	health.name = "Health"
	health.set_script(load("res://health/health.gd"))
	health.set("max_health", 3)
	e.add_child(health)
	status_node(e, health, body, -35.0)
	if kind == "guard":
		var aw := comp(e, "Awareness", "res://stealth/awareness.gd", Node2D.new()) as Node2D
		aw.position = Vector2(0, -6)
		e.set("chase_speed", 70.0)
	if kind == "coward":
		e.set("flee_below", 1)
	var agent := NavigationAgent2D.new()
	agent.name = "NavigationAgent2D"
	agent.path_desired_distance = 4.0
	agent.target_desired_distance = 4.0
	agent.radius = 6.0
	e.add_child(agent)
	var flash := Node.new()
	flash.name = "HitFlash"
	flash.set_script(load("res://hit_flash/hit_flash.gd"))
	flash.set("target", body)
	e.add_child(flash)
	var loot := Node.new()
	loot.name = "LootDrop"
	loot.set_script(load("res://loot/loot_drop.gd"))
	loot.set("pickup_scene", load("res://pickup/pickup.tscn"))
	loot.set("items", [COIN, COIN, HEART] as Array[ItemData])
	loot.set("chance", 0.9)
	e.add_child(loot)
	small_label(e, "Mark", Vector2(-10, -38), "!", 12, Color(1, 0.9, 0.3))
	small_label(e, "StateLabel", Vector2(-40, -27), "patrulha", 8, Color(1, 0.8, 0.8))
	if shooter:
		e.set("can_shoot", true)
		e.set("projectile_scene", load("res://projectile/projectile.tscn"))
		e.set("patrol_speed", 30.0)
		e.set("chase_speed", 45.0)
		e.set("sight_range", 160.0)
		save(e, "res://enemy/shooter.tscn")
	elif kind != "":
		save(e, "res://enemy/%s.tscn" % kind)
	else:
		save(e, "res://enemy/enemy.tscn")


## fire: bola de fogo do jogador (acerta inimigos e queima).
func build_projectile(fire: bool = false) -> void:
	var p := Area2D.new()
	p.name = "Fireball" if fire else "Projectile"
	p.set_script(load("res://projectile/projectile.gd"))
	p.collision_layer = 0
	p.collision_mask = L_WORLD
	shape(p, circle(2))
	var look := node2d(p, "Look")
	look.material = unshaded()
	var glow := Color(1.0, 0.5, 0.15, 0.55) if fire else Color(0.7, 0.4, 1.0, 0.5)
	var core := Color(1.0, 0.9, 0.5) if fire else Color(0.95, 0.85, 1.0)
	var r := 1.5 if fire else 1.0
	poly(look, "Glow", circle_pts(Vector2.ZERO, 4.5 * r, 4.5 * r, 10), glow).use_parent_material = true
	poly(look, "Core", circle_pts(Vector2.ZERO, 2.5 * r, 2.5 * r, 8), core).use_parent_material = true
	var hit := area(p, "Hitbox", "res://hitbox/hitbox.gd", L_PATTACK if fire else L_EATTACK, 0)
	hit.set("knockback", 140.0)
	hit.set("origin", p)
	shape(hit, circle(5 if fire else 3))
	var hurt := area(p, "Hurtbox", "res://hitbox/hurtbox.gd", 0, 0 if fire else L_PATTACK)
	shape(hurt, circle(5))
	if fire:
		p.set("puff_color", Color(1.0, 0.55, 0.2))
		var light := PointLight2D.new()
		light.name = "Light"
		light.texture = light_texture()
		light.texture_scale = 0.5
		light.color = Color(1, 0.6, 0.3)
		p.add_child(light)
		save(p, "res://projectile/fireball.tscn")
	else:
		save(p, "res://projectile/projectile.tscn")


func build_pickup() -> void:
	var p := Area2D.new()
	p.name = "Pickup"
	p.set_script(load("res://pickup/pickup.gd"))
	p.collision_layer = 0
	p.collision_mask = L_PLAYER
	p.set("item", COIN)
	shape(p, circle(6), Vector2(0, -3))
	shadow(p, 4)
	var icon := node2d(p, "Icon", Vector2(0, -4))
	icon.set_script(load("res://pickup/item_icon.gd"))
	save(p, "res://pickup/pickup.tscn")


func build_crate() -> void:
	var c := CharacterBody2D.new()
	c.name = "Crate"
	c.set_script(load("res://crate/crate.gd"))
	c.motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
	c.collision_layer = L_CRATE
	c.collision_mask = L_WORLD | L_ENEMY | L_CRATE
	shape(c, box(14, 14))
	var wood := Color(0.7, 0.48, 0.28)
	poly(c, "Side", rect_pts(-8, -4, 16, 12), wood.darkened(0.25))
	poly(c, "Top", rect_pts(-8, -10, 16, 8), wood)
	poly(c, "Plank", rect_pts(-8, -6.5, 16, 1), wood.darkened(0.35))
	poly(c, "Edge", rect_pts(-8, -2, 16, 1), wood.darkened(0.5))
	poly(c, "BandL", rect_pts(-6, -2, 1.5, 10), wood.darkened(0.45))
	poly(c, "BandR", rect_pts(4.5, -2, 1.5, 10), wood.darkened(0.45))
	save(c, "res://crate/crate.tscn")


func build_door() -> void:
	var d := StaticBody2D.new()
	d.name = "Door"
	d.collision_layer = L_WORLD
	d.collision_mask = 0
	shape(d, box(48, 16))
	var occ := LightOccluder2D.new()
	occ.name = "Occluder"
	d.add_child(occ)
	var it := area(d, "Interactable", "res://interactable/interactable.gd", L_INTERACT, 0)
	it.set("prompt_offset", Vector2(0, -20))
	shape(it, box(68, 36))
	# O script é @tool e mexe nos filhos: liga depois de montar.
	d.set_script(load("res://door/door.gd"))
	save(d, "res://door/door.tscn")


func build_chest() -> void:
	var c := StaticBody2D.new()
	c.name = "Chest"
	c.set_script(load("res://chest/chest.gd"))
	c.collision_layer = L_WORLD
	c.collision_mask = 0
	shape(c, box(14, 9), Vector2(0, 1))
	var wood := Color(0.62, 0.38, 0.2)
	poly(c, "Base", rect_pts(-7.5, -5, 15, 11), wood.darkened(0.15))
	poly(c, "Trim", rect_pts(-7.5, 4, 15, 2), wood.darkened(0.45))
	var lid := node2d(c, "Lid")
	poly(lid, "Top", rect_pts(-8, -11, 16, 7), wood)
	poly(lid, "Band", rect_pts(-8, -5.5, 16, 1.5), Color(0.85, 0.7, 0.3))
	poly(lid, "Lock", rect_pts(-1.5, -6.5, 3, 4), Color(0.95, 0.8, 0.35))
	var open := node2d(c, "Open")
	poly(open, "Inside", rect_pts(-7, -6, 14, 4), Color(0.15, 0.08, 0.05))
	poly(open, "LidUp", rect_pts(-8, -15, 16, 9), wood.darkened(0.3))
	poly(open, "Band", rect_pts(-8, -8, 16, 1.5), Color(0.85, 0.7, 0.3))
	var it := area(c, "Interactable", "res://interactable/interactable.gd", L_INTERACT, 0)
	it.set("prompt_offset", Vector2(0, -24))
	shape(it, circle(12), Vector2(0, -2))
	save(c, "res://chest/chest.tscn")


func build_sign() -> void:
	var s := StaticBody2D.new()
	s.name = "SignPost"
	s.set_script(load("res://sign/sign_post.gd"))
	s.collision_layer = L_WORLD
	s.collision_mask = 0
	shape(s, box(12, 6), Vector2(0, 1))
	var wood := Color(0.72, 0.52, 0.32)
	poly(s, "Post", rect_pts(-1.5, -8, 3, 12), wood.darkened(0.4))
	poly(s, "Board", rect_pts(-8, -17, 16, 10), wood.darkened(0.3))
	poly(s, "Face", rect_pts(-7, -16, 14, 8), wood)
	for i in 3:
		poly(s, "Line%d" % i, rect_pts(-5, -14.5 + i * 2.2, 10 - i * 3, 1), wood.darkened(0.5))
	var it := area(s, "Interactable", "res://interactable/interactable.gd", L_INTERACT, 0)
	it.set("prompt_offset", Vector2(0, -26))
	shape(it, circle(12), Vector2(0, -2))
	save(s, "res://sign/sign_post.tscn")


func build_floor_button() -> void:
	var b := Area2D.new()
	b.name = "FloorButton"
	b.set_script(load("res://floor_button/floor_button.gd"))
	b.collision_layer = 0
	b.collision_mask = L_PLAYER | L_CRATE
	shape(b, box(8, 8))
	poly(b, "Base", rect_pts(-7, -7, 14, 14), Color(0.25, 0.25, 0.3))
	poly(b, "Ring", rect_pts(-6, -6, 12, 12), Color(0.15, 0.15, 0.18))
	var up := node2d(b, "Up")
	poly(up, "Side", rect_pts(-5, -4, 10, 8), Color(0.55, 0.15, 0.15))
	poly(up, "Top", rect_pts(-5, -6, 10, 7), Color(0.9, 0.3, 0.3))
	var down := node2d(b, "Down")
	down.visible = false
	poly(down, "Top", rect_pts(-5, -4, 10, 8), Color(0.45, 0.75, 0.4))
	save(b, "res://floor_button/floor_button.tscn")


func build_breakable(bush: bool) -> void:
	var b := StaticBody2D.new()
	b.name = "Bush" if bush else "Pot"
	b.set_script(load("res://breakable/breakable.gd"))
	b.collision_layer = L_WORLD
	b.collision_mask = 0
	shape(b, box(12, 8), Vector2(0, 0))
	if bush:
		var g := Color(0.3, 0.6, 0.3)
		poly(b, "Back", circle_pts(Vector2(0, -5), 7.5, 6.5, 12), g.darkened(0.3))
		poly(b, "LeafL", circle_pts(Vector2(-3.5, -4), 4.5, 4.5, 10), g)
		poly(b, "LeafR", circle_pts(Vector2(3.5, -4), 4.5, 4.5, 10), g)
		poly(b, "LeafT", circle_pts(Vector2(0, -8), 4.5, 4, 10), g.lightened(0.15))
		b.set("piece_color", g.lightened(0.1))
	else:
		var clay := Color(0.78, 0.45, 0.28)
		poly(b, "Belly", circle_pts(Vector2(0, -4), 6.5, 6.5, 14), clay)
		poly(b, "Shade", PackedVector2Array([Vector2(2, -9), Vector2(6, -5), Vector2(5, 0), Vector2(1, 2)]), clay.darkened(0.25))
		poly(b, "Neck", rect_pts(-3.5, -12, 7, 3), clay.darkened(0.15))
		poly(b, "Rim", rect_pts(-4.5, -13, 9, 2), clay.lightened(0.15))
		poly(b, "Hole", rect_pts(-2.5, -13, 5, 1), Color(0.15, 0.08, 0.05))
		b.set("piece_color", clay)
	var hurt := area(b, "Hurtbox", "res://hitbox/hurtbox.gd", 0, L_PATTACK)
	shape(hurt, circle(7), Vector2(0, -4))
	var loot := Node.new()
	loot.name = "LootDrop"
	loot.set_script(load("res://loot/loot_drop.gd"))
	loot.set("pickup_scene", load("res://pickup/pickup.tscn"))
	loot.set("items", [COIN, COIN, HEART] as Array[ItemData])
	loot.set("chance", 0.5)
	b.add_child(loot)
	save(b, "res://breakable/bush.tscn" if bush else "res://breakable/pot.tscn")


func build_pit() -> void:
	var p := Area2D.new()
	p.name = "Pit"
	p.collision_layer = 0
	p.collision_mask = L_PLAYER | L_ENEMY
	shape(p, box(22, 22))
	var obstacle := NavigationObstacle2D.new()
	obstacle.name = "NavObstacle"
	obstacle.affect_navigation_mesh = true
	obstacle.avoidance_enabled = false
	p.add_child(obstacle)
	p.set_script(load("res://pit/pit.gd"))
	save(p, "res://pit/pit.tscn")


func build_torch() -> void:
	var t := Node2D.new()
	t.name = "Torch"
	t.set_script(load("res://torch/torch.gd"))
	shadow(t, 4)
	poly(t, "Pole", rect_pts(-1.5, -10, 3, 10), Color(0.3, 0.22, 0.18))
	poly(t, "Bowl", PackedVector2Array([Vector2(-4.5, -13), Vector2(4.5, -13), Vector2(3, -9.5), Vector2(-3, -9.5)]), Color(0.45, 0.4, 0.38))
	var flame := node2d(t, "Flame", Vector2(0, -13))
	flame.material = unshaded()
	poly(flame, "Outer", PackedVector2Array([Vector2(-3.5, 0), Vector2(-3, -3), Vector2(0, -9), Vector2(3, -3), Vector2(3.5, 0)]), Color(1, 0.55, 0.2)).use_parent_material = true
	poly(flame, "Inner", PackedVector2Array([Vector2(-1.8, 0), Vector2(0, -5), Vector2(1.8, 0)]), Color(1, 0.92, 0.5)).use_parent_material = true
	var light := PointLight2D.new()
	light.name = "Light"
	light.texture = light_texture()
	light.texture_scale = 1.6
	light.shadow_enabled = true
	light.shadow_filter = PointLight2D.SHADOW_FILTER_PCF5
	light.position = Vector2(0, -14)
	t.add_child(light)
	var base := StaticBody2D.new()
	base.name = "Base"
	base.collision_layer = L_WORLD
	base.collision_mask = 0
	t.add_child(base)
	shape(base, circle(3))
	save(t, "res://torch/torch.tscn")


func build_boss() -> void:
	var b := CharacterBody2D.new()
	b.name = "Boss"
	b.set_script(load("res://boss/boss.gd"))
	b.motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
	b.collision_layer = L_ENEMY
	b.collision_mask = L_WORLD | L_CRATE
	shape(b, circle(11), Vector2(0, -6))
	shadow(b, 16)
	var body := node2d(b, "Body")
	var col := Color(0.75, 0.25, 0.45)
	var blob := PackedVector2Array()
	for i in 17:
		var a := PI + PI * i / 16.0
		blob.append(Vector2(cos(a) * 16.0, -10 + sin(a) * 16.0))
	blob.append(Vector2(16, 0))
	blob.append(Vector2(-16, 0))
	poly(body, "Blob", blob, col)
	poly(body, "Shine", circle_pts(Vector2(-7, -19), 3, 2.4, 8), col.lightened(0.45))
	poly(body, "Crown", PackedVector2Array([Vector2(-8, -24), Vector2(-8, -31), Vector2(-4, -27), Vector2(0, -33),
		Vector2(4, -27), Vector2(8, -31), Vector2(8, -24)]), Color(1, 0.82, 0.3))
	var eyes := node2d(body, "Eyes")
	poly(eyes, "EyeL", circle_pts(Vector2(-5, -12), 3, 3.5, 8), Color.WHITE)
	poly(eyes, "EyeR", circle_pts(Vector2(5, -12), 3, 3.5, 8), Color.WHITE)
	poly(eyes, "PupilL", rect_pts(-6, -13, 2, 3), Color(0.1, 0.05, 0.1))
	poly(eyes, "PupilR", rect_pts(4, -13, 2, 3), Color(0.1, 0.05, 0.1))
	var health := Node.new()
	health.name = "Health"
	health.set_script(load("res://health/health.gd"))
	health.set("max_health", 24)
	b.add_child(health)
	var st := status_node(b, health, body, -60.0)
	st.set("immune", [&"freeze"] as Array[StringName])
	var hurt := area(b, "Hurtbox", "res://hitbox/hurtbox.gd", 0, L_PATTACK)
	shape(hurt, circle(15), Vector2(0, -10))
	for n: String in ["Touch", "Slam", "Charge"]:
		var h := area(b, n, "res://hitbox/hitbox.gd", L_EATTACK, 0)
		h.set("origin", b)
		h.set("attacker", b)
		h.set("knockback", 260.0 if n != "Touch" else 180.0)
		h.set("damage", 2 if n == "Slam" else 1)
		h.set("once_per_attack", n != "Touch")
		shape(h, circle(34.0 if n == "Slam" else 13.0), Vector2(0, 0 if n == "Slam" else -8))
	comp(b, "HitFlash", "res://hit_flash/hit_flash.gd").set("target", body)
	b.set("projectile_scene", load("res://projectile/projectile.tscn"))
	small_label(b, "StateLabel", Vector2(-40, -52), "dormindo", 8, Color(1, 0.8, 0.9))
	save(b, "res://boss/boss.tscn")


func build_ally() -> void:
	var a := CharacterBody2D.new()
	a.name = "Ally"
	a.set_script(load("res://ally/ally.gd"))
	a.motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
	a.collision_layer = L_ALLY
	a.collision_mask = L_WORLD | L_CRATE
	shape(a, circle(5), Vector2(0, -4))
	shadow(a, 6)
	var body := node2d(a, "Body")
	poly(body, "FootL", rect_pts(-4, -2.5, 3, 2.5), Color(0.25, 0.2, 0.3))
	poly(body, "FootR", rect_pts(1, -2.5, 3, 2.5), Color(0.25, 0.2, 0.3))
	poly(body, "Torso", PackedVector2Array([Vector2(-4, -11), Vector2(4, -11), Vector2(5.5, -8), Vector2(5, -2), Vector2(-5, -2), Vector2(-5.5, -8)]), Color(0.3, 0.45, 0.85))
	poly(body, "Head", circle_pts(Vector2(0, -14.5), 5, 4.7), Color(0.85, 0.65, 0.5))
	poly(body, "Hood", PackedVector2Array([Vector2(-5.5, -13), Vector2(-5, -18), Vector2(0, -20.5), Vector2(5, -18), Vector2(5.5, -13), Vector2(3, -17), Vector2(-3, -17)]), Color(0.2, 0.3, 0.6))
	poly(body, "EyeL", rect_pts(-2.5, -14.5, 1, 2), Color(0.1, 0.1, 0.15))
	poly(body, "EyeR", rect_pts(1.5, -14.5, 1, 2), Color(0.1, 0.1, 0.15))
	var health := Node.new()
	health.name = "Health"
	health.set_script(load("res://health/health.gd"))
	health.set("max_health", 4)
	a.add_child(health)
	status_node(a, health, body, -42.0)
	var agent := NavigationAgent2D.new()
	agent.name = "NavigationAgent2D"
	agent.path_desired_distance = 4.0
	agent.target_desired_distance = 4.0
	agent.radius = 6.0
	a.add_child(agent)
	var sword := area(a, "Sword", "res://hitbox/hitbox.gd", L_PATTACK, 0)
	sword.position = Vector2(0, -6)
	sword.set("knockback", 160.0)
	sword.set("once_per_attack", true)
	sword.set("origin", a)
	sword.set("attacker", a)
	shape(sword, box(14, 18), Vector2(10, 0))
	var hurt := area(a, "Hurtbox", "res://hitbox/hurtbox.gd", 0, L_EATTACK)
	shape(hurt, circle(6), Vector2(0, -7))
	comp(a, "HitFlash", "res://hit_flash/hit_flash.gd").set("target", body)
	small_label(a, "StateLabel", Vector2(-40, -36), "esperando", 8, Color(0.75, 0.85, 1))
	save(a, "res://ally/ally.tscn")


func build_hiding(closet: bool) -> void:
	var h := Node2D.new()
	h.name = "Closet" if closet else "HideBush"
	if closet:
		var wall := StaticBody2D.new()
		wall.name = "Wall"
		wall.collision_layer = L_WORLD
		wall.collision_mask = 0
		h.add_child(wall)
		shape(wall, box(18, 8), Vector2(0, -4))
		var it := area(h, "Interactable", "res://interactable/interactable.gd", L_INTERACT, 0)
		it.set("prompt_offset", Vector2(0, -38))
		shape(it, box(20, 14), Vector2(0, 4))
	else:
		var cover := area(h, "Cover", "", 0, L_PLAYER)
		shape(cover, circle(10), Vector2(0, -4))
	h.set_script(load("res://stealth/hiding_spot.gd"))
	h.set("kind", 1 if closet else 0)
	if closet:
		h.set("color", Color(0.55, 0.38, 0.25))
	save(h, "res://stealth/closet.tscn" if closet else "res://stealth/hide_bush.tscn")


func build_status_zone() -> void:
	var z := Area2D.new()
	z.name = "StatusZone"
	z.collision_layer = 0
	z.collision_mask = L_PLAYER | L_ENEMY | L_ALLY
	z.set_script(load("res://status_effects/status_zone.gd"))
	z.set("effect", POISON)
	save(z, "res://status_effects/status_zone.tscn")


func build_room() -> void:
	var r := Node2D.new()
	r.name = "Room"
	r.set_script(load("res://room/room.gd"))
	save(r, "res://room/room.tscn")


func build_camera() -> void:
	var c := Camera2D.new()
	c.name = "RoomCamera"
	c.set_script(load("res://room_camera/room_camera.gd"))
	save(c, "res://room_camera/room_camera.tscn")


func _init() -> void:
	# Ordem: quem é usado por outra cena vem antes.
	build_pickup()
	build_projectile()
	build_projectile(true)
	build_player()
	build_enemy(false)
	build_enemy(true)
	build_enemy(false, "guard")
	build_enemy(false, "coward")
	build_enemy(false, "poison")
	build_boss()
	build_ally()
	build_hiding(false)
	build_hiding(true)
	build_status_zone()
	build_crate()
	build_door()
	build_chest()
	build_sign()
	build_floor_button()
	build_breakable(false)
	build_breakable(true)
	build_pit()
	build_torch()
	build_room()
	build_camera()
	quit()
