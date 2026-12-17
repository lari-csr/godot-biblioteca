extends SceneTree
# Gera as cenas de cada pasta (câmera, jogador, caixas, mecanismos, inimigo, tocha...).
# godot --headless --path . -s res://tools/build_scenes.gd

# Camadas de física (bits)
const MUNDO := 1
const JOGADOR := 2
const INIMIGO := 4
const OBJETOS := 8
const HURT_JOGADOR := 16
const HURT_INIMIGO := 32
const INTERACAO := 64


func add(parent: Node, child: Node, root: Node, n := "") -> Node:
	if n != "":
		child.name = n
	parent.add_child(child)
	child.owner = root
	return child


func save(root: Node, path: String) -> void:
	var ps := PackedScene.new()
	ps.pack(root)
	var err := ResourceSaver.save(ps, path)
	print("salvo ", path, " -> ", error_string(err))
	root.free()


func mat(color: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	return m


func mesh_box(size: Vector3, color: Color) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var b := BoxMesh.new()
	b.size = size
	b.material = mat(color)
	mi.mesh = b
	return mi


func mesh_cyl(radius: float, height: float, color: Color) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var c := CylinderMesh.new()
	c.top_radius = radius
	c.bottom_radius = radius
	c.height = height
	c.material = mat(color)
	mi.mesh = c
	return mi


func shape_box(size: Vector3) -> CollisionShape3D:
	var cs := CollisionShape3D.new()
	var b := BoxShape3D.new()
	b.size = size
	cs.shape = b
	return cs


func shape_capsule(radius: float, height: float) -> CollisionShape3D:
	var cs := CollisionShape3D.new()
	var c := CapsuleShape3D.new()
	c.radius = radius
	c.height = height
	cs.shape = c
	cs.position.y = height * 0.5
	return cs


## Area3D com Interactable (camada "interacao").
func interactable(parent: Node, root: Node, size: Vector3, pos: Vector3, prompt: String) -> Area3D:
	var a := Area3D.new()
	a.set_script(load("res://interaction/interactable.gd"))
	a.collision_layer = INTERACAO
	a.collision_mask = 0
	a.monitoring = false
	a.position = pos
	a.set("prompt", prompt)
	add(parent, a, root, "Interactable")
	add(a, shape_box(size), root, "Shape")
	return a


## Textura redonda e suave (para partículas), sem arquivo externo.
func soft_texture() -> GradientTexture2D:
	var g := Gradient.new()
	g.set_color(0, Color(1, 1, 1, 1))
	g.set_color(1, Color(1, 1, 1, 0))
	var t := GradientTexture2D.new()
	t.gradient = g
	t.fill = GradientTexture2D.FILL_RADIAL
	t.fill_from = Vector2(0.5, 0.5)
	t.fill_to = Vector2(0.5, 0.0)
	t.width = 64
	t.height = 64
	return t


func particle_material(additive: bool) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.vertex_color_use_as_albedo = true
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	if additive:
		m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	m.albedo_texture = soft_texture()
	return m


# ---------------- câmera e jogador ----------------

func build_rig() -> void:
	var rig := Node3D.new()
	rig.name = "CameraRig"
	rig.set_script(load("res://camera_rig/camera_rig.gd"))
	var yaw := add(rig, Node3D.new(), rig, "Yaw") as Node3D
	var pitch := add(yaw, Node3D.new(), rig, "Pitch") as Node3D
	pitch.rotation_degrees.x = -20.0
	var arm := SpringArm3D.new()
	var sphere := SphereShape3D.new()
	sphere.radius = 0.2
	arm.shape = sphere
	arm.collision_mask = MUNDO  # caixas e inimigos não empurram a câmera
	arm.spring_length = 4.0
	arm.margin = 0.05
	add(pitch, arm, rig, "SpringArm3D")
	var cam := Camera3D.new()
	cam.current = true
	cam.fov = 70.0
	cam.near = 0.05
	add(arm, cam, rig, "Camera3D")
	rig.set("yaw_node", yaw)
	rig.set("pitch_node", pitch)
	rig.set("spring_arm", arm)
	rig.set("camera", cam)
	save(rig, "res://camera_rig/camera_rig.tscn")


func build_player() -> void:
	var p := CharacterBody3D.new()
	p.name = "Player"
	p.set_script(load("res://player/player.gd"))
	p.add_to_group("player", true)
	p.collision_layer = JOGADOR
	p.collision_mask = MUNDO | INIMIGO | OBJETOS
	p.floor_max_angle = deg_to_rad(46.0)
	p.floor_snap_length = 0.45
	p.floor_constant_speed = true
	p.floor_stop_on_slope = true
	var col := add(p, shape_capsule(0.35, 1.8), p, "Collision") as CollisionShape3D

	var model := add(p, Node3D.new(), p, "Model") as Node3D
	var body := MeshInstance3D.new()
	var cm := CapsuleMesh.new()
	cm.radius = 0.35
	cm.height = 1.8
	cm.material = mat(Color(0.95, 0.55, 0.2))
	body.mesh = cm
	body.position.y = 0.9
	body.layers = 2  # escondido na 1ª pessoa
	add(model, body, p, "Body")
	var visor := mesh_box(Vector3(0.45, 0.16, 0.2), Color(0.15, 0.2, 0.3))
	visor.position = Vector3(0, 1.5, -0.28)  # frente = -Z
	visor.layers = 2
	add(model, visor, p, "Visor")
	# golpe: um bastão que varre na frente
	var swing := add(model, Node3D.new(), p, "Swing") as Node3D
	swing.position.y = 1.1
	var stick := mesh_box(Vector3(0.08, 0.08, 1.0), Color(0.9, 0.9, 1.0))
	stick.position.z = -0.7
	add(swing, stick, p, "Stick")
	var hitbox := Area3D.new()
	hitbox.set_script(load("res://combat/hitbox.gd"))
	hitbox.collision_layer = 0
	hitbox.collision_mask = HURT_INIMIGO
	hitbox.position = Vector3(0, 1.0, -0.9)
	add(model, hitbox, p, "Hitbox")
	add(hitbox, shape_box(Vector3(1.4, 1.2, 1.2)), p, "Shape")

	var health := Node.new()
	health.set_script(load("res://combat/health.gd"))
	health.set("max_health", 5)
	health.set("invulnerable_time", 0.8)
	add(p, health, p, "Health")
	var hurtbox := Area3D.new()
	hurtbox.set_script(load("res://combat/hurtbox.gd"))
	hurtbox.collision_layer = HURT_JOGADOR
	hurtbox.collision_mask = 0
	hurtbox.monitoring = false
	add(p, hurtbox, p, "Hurtbox")
	add(hurtbox, shape_capsule(0.4, 1.8), p, "Shape")
	hurtbox.set("health", health)
	hitbox.set("ignore", hurtbox)

	var target := Marker3D.new()
	target.position.y = 1.6
	add(p, target, p, "CameraTarget")
	var rig := (load("res://camera_rig/camera_rig.tscn") as PackedScene).instantiate()
	add(p, rig, p)
	rig.set("target", target)

	var inter := Node.new()
	inter.set_script(load("res://interaction/interactor.gd"))
	add(p, inter, p, "Interactor")
	inter.set("camera", rig.get_node("Yaw/Pitch/SpringArm3D/Camera3D"))
	inter.set("body", p)
	inter.set("reach_origin", target)

	p.set("camera_rig", rig)
	p.set("model", model)
	p.set("camera_target", target)
	p.set("collision", col)
	p.set("health", health)
	p.set("hurtbox", hurtbox)
	p.set("hitbox", hitbox)
	p.set("swing", swing)
	p.set("interactor", inter)
	save(p, "res://player/player.tscn")


# ---------------- objetos físicos ----------------

func build_rigid(path: String, n: String, size: Vector3, mass: float, color: Color, carry: bool, sphere := false) -> void:
	var rb := RigidBody3D.new()
	rb.name = n
	rb.mass = mass
	rb.collision_layer = OBJETOS
	rb.collision_mask = MUNDO | JOGADOR | INIMIGO | OBJETOS
	var pm := PhysicsMaterial.new()
	pm.friction = 0.6
	pm.bounce = 0.4 if sphere else 0.05
	rb.physics_material_override = pm
	if carry:
		rb.add_to_group("carregavel", true)
	var mi := MeshInstance3D.new()
	var cs := CollisionShape3D.new()
	if sphere:
		var sm := SphereMesh.new()
		sm.radius = size.x * 0.5
		sm.height = size.x
		sm.material = mat(color)
		mi.mesh = sm
		var ss := SphereShape3D.new()
		ss.radius = size.x * 0.5
		cs.shape = ss
	else:
		var bm := BoxMesh.new()
		bm.size = size
		bm.material = mat(color)
		mi.mesh = bm
		var bs := BoxShape3D.new()
		bs.size = size
		cs.shape = bs
	add(rb, mi, rb, "Mesh")
	add(rb, cs, rb, "Shape")
	if not sphere:
		# Entra na navegação quando parada (NavRebaker refaz) e os agentes desviam dela andando.
		rb.add_to_group("navigation_source", true)
		var ob := NavigationObstacle3D.new()
		var hx := size.x * 0.5
		ob.vertices = PackedVector3Array([Vector3(-hx, 0, -hx), Vector3(hx, 0, -hx), Vector3(hx, 0, hx), Vector3(-hx, 0, hx)])
		ob.height = size.y
		ob.position.y = -size.y * 0.5
		ob.affect_navigation_mesh = true
		ob.avoidance_enabled = true
		ob.radius = hx * 1.2
		add(rb, ob, rb, "NavObstacle")
	save(rb, path)


# ---------------- mecanismos ----------------

func build_door() -> void:
	var d := Node3D.new()
	d.name = "Door"
	d.set_script(load("res://mechanisms/door.gd"))
	var leaf := AnimatableBody3D.new()
	leaf.collision_layer = MUNDO
	leaf.collision_mask = 0
	leaf.add_to_group("navigation_source", true)  # porta fechada corta o caminho
	add(d, leaf, d, "Leaf")
	var m := mesh_box(Vector3(2.0, 2.5, 0.2), Color(0.55, 0.35, 0.2))
	m.position = Vector3(1.0, 1.25, 0)  # origem da folha = dobradiça
	add(leaf, m, d, "Mesh")
	var knob := mesh_box(Vector3(0.12, 0.12, 0.35), Color(0.9, 0.8, 0.3))
	knob.position = Vector3(1.75, 1.1, 0)
	add(leaf, knob, d, "Knob")
	var s := shape_box(Vector3(2.0, 2.5, 0.2))
	s.position = m.position
	add(leaf, s, d, "Shape")
	var it := interactable(leaf, d, Vector3(2.0, 2.5, 0.5), m.position, "Abrir")
	d.set("leaf", leaf)
	d.set("interactable", it)
	save(d, "res://mechanisms/door.tscn")


func build_lever() -> void:
	var l := Node3D.new()
	l.name = "Lever"
	l.set_script(load("res://mechanisms/lever.gd"))
	var base := mesh_box(Vector3(0.6, 0.2, 0.4), Color(0.3, 0.3, 0.35))
	base.position.y = 0.1
	add(l, base, l, "Base")
	var handle := add(l, Node3D.new(), l, "Handle") as Node3D
	handle.position.y = 0.2
	var bar := mesh_cyl(0.04, 0.7, Color(0.7, 0.7, 0.75))
	bar.position.y = 0.35
	add(handle, bar, l, "Bar")
	var knob := mesh_box(Vector3(0.15, 0.15, 0.15), Color(0.9, 0.25, 0.2))
	knob.position.y = 0.72
	add(handle, knob, l, "Knob")
	var it := interactable(l, l, Vector3(0.8, 1.1, 0.8), Vector3(0, 0.55, 0), "Ligar alavanca")
	l.set("interactable", it)
	l.set("handle", handle)
	save(l, "res://mechanisms/lever.tscn")


func build_button() -> void:
	var b := Node3D.new()
	b.name = "WallButton"
	b.set_script(load("res://mechanisms/wall_button.gd"))
	add(b, mesh_box(Vector3(0.45, 0.45, 0.06), Color(0.3, 0.3, 0.35)), b, "Plate")
	var cap := mesh_cyl(0.13, 0.12, Color(0.9, 0.2, 0.2))
	cap.rotation_degrees.x = 90.0  # cilindro deitado, frente = +Z
	cap.position.z = 0.08
	add(b, cap, b, "Cap")
	var it := interactable(b, b, Vector3(0.6, 0.6, 0.5), Vector3(0, 0, 0.2), "Apertar botão")
	b.set("interactable", it)
	b.set("cap", cap)
	save(b, "res://mechanisms/wall_button.tscn")


func build_plate() -> void:
	var a := Area3D.new()
	a.name = "PressurePlate"
	a.set_script(load("res://mechanisms/pressure_plate.gd"))
	a.collision_layer = 0
	a.collision_mask = JOGADOR | OBJETOS
	var s := shape_box(Vector3(1.4, 0.5, 1.4))
	s.position.y = 0.25
	add(a, s, a, "Shape")
	var plate := mesh_box(Vector3(1.5, 0.08, 1.5), Color(0.85, 0.75, 0.2))
	plate.position.y = 0.04
	add(a, plate, a, "Plate")
	a.set("plate", plate)
	save(a, "res://mechanisms/pressure_plate.tscn")


func build_platform() -> void:
	var p := AnimatableBody3D.new()
	p.name = "MovingPlatform"
	p.set_script(load("res://moving_platform/moving_platform.gd"))
	p.collision_layer = MUNDO
	p.collision_mask = 0
	add(p, mesh_box(Vector3(3, 0.3, 3), Color(0.4, 0.75, 0.85)), p, "Mesh")
	add(p, shape_box(Vector3(3, 0.3, 3)), p, "Shape")
	save(p, "res://moving_platform/moving_platform.tscn")


func build_trigger() -> void:
	var a := Area3D.new()
	a.name = "TriggerArea"
	a.set_script(load("res://trigger_area/trigger_area.gd"))
	a.collision_layer = 0
	a.collision_mask = JOGADOR
	var s := shape_box(Vector3(4, 3, 4))
	s.shape.resource_local_to_scene = true  # cada instância pode mudar o tamanho
	s.position.y = 1.5
	add(a, s, a, "Shape")
	save(a, "res://trigger_area/trigger_area.tscn")


# ---------------- inimigo ----------------

func build_enemy() -> void:
	var e := CharacterBody3D.new()
	e.name = "Enemy"
	e.set_script(load("res://enemy/enemy.gd"))
	e.add_to_group("enemy", true)
	e.collision_layer = INIMIGO
	e.collision_mask = MUNDO | JOGADOR | INIMIGO | OBJETOS
	add(e, shape_capsule(0.4, 1.8), e, "Collision")
	var model := add(e, Node3D.new(), e, "Model") as Node3D
	var body := MeshInstance3D.new()
	var cm := CapsuleMesh.new()
	cm.radius = 0.4
	cm.height = 1.8
	cm.material = mat(Color(0.75, 0.2, 0.25))
	body.mesh = cm
	body.position.y = 0.9
	add(model, body, e, "Body")
	var eyes := mesh_box(Vector3(0.5, 0.12, 0.2), Color(1, 0.9, 0.3))
	eyes.position = Vector3(0, 1.45, -0.33)
	add(model, eyes, e, "Eyes")
	var hitbox := Area3D.new()
	hitbox.set_script(load("res://combat/hitbox.gd"))
	hitbox.collision_layer = 0
	hitbox.collision_mask = HURT_JOGADOR
	hitbox.position = Vector3(0, 1.0, -0.9)
	hitbox.set("knockback", 7.0)
	add(model, hitbox, e, "Hitbox")
	add(hitbox, shape_box(Vector3(1.2, 1.2, 1.2)), e, "Shape")
	var health := Node.new()
	health.set_script(load("res://combat/health.gd"))
	health.set("max_health", 3)
	health.set("invulnerable_time", 0.3)
	add(e, health, e, "Health")
	var hurtbox := Area3D.new()
	hurtbox.set_script(load("res://combat/hurtbox.gd"))
	hurtbox.collision_layer = HURT_INIMIGO
	hurtbox.collision_mask = 0
	hurtbox.monitoring = false
	add(e, hurtbox, e, "Hurtbox")
	add(hurtbox, shape_capsule(0.45, 1.8), e, "Shape")
	hurtbox.set("health", health)
	hitbox.set("ignore", hurtbox)
	var agent := NavigationAgent3D.new()
	agent.path_desired_distance = 0.5
	agent.target_desired_distance = 0.6
	agent.radius = 0.45
	agent.height = 1.8
	agent.path_height_offset = 0.5  # a malha fica 0,5 m acima do chão (altura da célula)
	agent.avoidance_enabled = true  # desvia dos outros inimigos
	agent.max_speed = 4.2
	add(e, agent, e, "NavigationAgent3D")
	var label := Label3D.new()
	label.position.y = 2.2
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.font_size = 48
	label.pixel_size = 0.006
	label.outline_size = 8
	label.modulate = Color(1, 0.4, 0.4)
	add(e, label, e, "Life")
	e.set("agent", agent)
	e.set("model", model)
	e.set("health", health)
	e.set("hurtbox", hurtbox)
	e.set("hitbox", hitbox)
	e.set("life_label", label)
	save(e, "res://enemy/enemy.tscn")


# ---------------- tocha e poeira ----------------

func build_torch() -> void:
	var t := Node3D.new()
	t.name = "Torch"
	t.set_script(load("res://torch/torch.gd"))
	var pole := mesh_cyl(0.06, 1.6, Color(0.4, 0.26, 0.15))
	pole.position.y = 0.8
	add(t, pole, t, "Pole")
	var cup := mesh_cyl(0.13, 0.15, Color(0.25, 0.25, 0.28))
	cup.position.y = 1.62
	add(t, cup, t, "Cup")
	var sb := StaticBody3D.new()
	sb.collision_layer = MUNDO
	add(t, sb, t, "Body")
	var cs := CollisionShape3D.new()
	var cyl := CylinderShape3D.new()
	cyl.radius = 0.12
	cyl.height = 1.7
	cs.shape = cyl
	cs.position.y = 0.85
	add(sb, cs, t, "Shape")
	var light := OmniLight3D.new()
	light.position.y = 1.9
	light.light_color = Color(1.0, 0.6, 0.28)
	light.omni_range = 7.0
	light.light_energy = 2.0
	add(t, light, t, "Light")

	var fire := CPUParticles3D.new()
	fire.position.y = 1.72
	fire.amount = 28
	fire.lifetime = 0.7
	fire.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	fire.emission_sphere_radius = 0.07
	fire.direction = Vector3.UP
	fire.spread = 12.0
	fire.gravity = Vector3(0, 1.5, 0)  # fogo sobe
	fire.initial_velocity_min = 0.2
	fire.initial_velocity_max = 0.5
	fire.scale_amount_min = 0.6
	fire.scale_amount_max = 1.0
	var curve := Curve.new()
	curve.add_point(Vector2(0, 1))
	curve.add_point(Vector2(1, 0.1))
	fire.scale_amount_curve = curve
	var ramp := Gradient.new()
	ramp.set_color(0, Color(1, 0.9, 0.45, 1))
	ramp.set_color(1, Color(0.5, 0.1, 0.05, 0))
	ramp.add_point(0.4, Color(1, 0.45, 0.1, 0.9))
	fire.color_ramp = ramp
	var q := QuadMesh.new()
	q.size = Vector2(0.28, 0.28)
	q.material = particle_material(true)
	fire.mesh = q
	fire.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add(t, fire, t, "Fire")
	var it := interactable(t, t, Vector3(0.5, 0.6, 0.5), Vector3(0, 1.7, 0), "Apagar tocha")
	t.set("light", light)
	t.set("fire", fire)
	t.set("interactable", it)
	save(t, "res://torch/torch.tscn")


func build_dust() -> void:
	var d := CPUParticles3D.new()
	d.name = "Dust"
	d.amount = 160
	d.lifetime = 10.0
	d.preprocess = 10.0
	d.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	d.emission_box_extents = Vector3(14, 2.5, 14)
	d.direction = Vector3(1, 0.2, 0)
	d.spread = 180.0
	d.gravity = Vector3.ZERO
	d.initial_velocity_min = 0.05
	d.initial_velocity_max = 0.2
	d.scale_amount_min = 0.5
	d.scale_amount_max = 1.2
	var ramp := Gradient.new()  # aparece e some devagar
	ramp.set_color(0, Color(1, 0.95, 0.8, 0))
	ramp.set_color(1, Color(1, 0.95, 0.8, 0))
	ramp.add_point(0.5, Color(1, 0.95, 0.8, 0.6))
	d.color_ramp = ramp
	var q := QuadMesh.new()
	q.size = Vector2(0.05, 0.05)
	q.material = particle_material(false)
	d.mesh = q
	d.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	save(d, "res://environment/dust.tscn")


func build_main_menu() -> void:
	var m := Control.new()
	m.name = "MainMenu"
	m.set_anchors_preset(Control.PRESET_FULL_RECT)
	m.set_script(load("res://menu/main_menu.gd"))
	save(m, "res://menu/main_menu.tscn")


func _initialize() -> void:
	build_main_menu()
	build_rig()
	build_player()
	build_rigid("res://props/crate.tscn", "Crate", Vector3(0.6, 0.6, 0.6), 3.0, Color(0.8, 0.6, 0.35), true)
	build_rigid("res://props/heavy_box.tscn", "HeavyBox", Vector3(1.2, 1.2, 1.2), 40.0, Color(0.45, 0.4, 0.5), false)
	build_rigid("res://props/ball.tscn", "Ball", Vector3(0.6, 0, 0), 1.5, Color(0.3, 0.6, 1.0), true, true)
	build_door()
	build_lever()
	build_button()
	build_plate()
	build_platform()
	build_trigger()
	build_enemy()
	build_torch()
	build_dust()
	quit()
