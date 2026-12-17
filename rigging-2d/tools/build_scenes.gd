extends SceneTree
# Gera o personagem humanoide, as poses e movimentos (.tres) e a cena de demo.
# godot --headless --path . -s res://tools/build_scenes.gd
# Atenção: sobrescreve os arquivos. Depois de editar no editor, não rode de novo.

const H := "res://characters/humanoid/"

# Cores por parte (o lado de trás, "L", fica mais escuro).
const SKIN := Color(0.96, 0.8, 0.65)
const NECK := Color(0.85, 0.66, 0.52)
const HAIR := Color(0.3, 0.2, 0.15)
const PELVIS := Color(0.22, 0.27, 0.45)
const SPINE := Color(0.2, 0.55, 0.65)
const CHEST := Color(0.27, 0.66, 0.76)
const UPPER_ARM := Color(0.95, 0.55, 0.25)
const FOREARM := Color(0.98, 0.8, 0.3)
const HAND := Color(0.95, 0.75, 0.58)
const THIGH := Color(0.27, 0.42, 0.82)
const SHIN := Color(0.56, 0.36, 0.76)
const FOOT := Color(0.38, 0.26, 0.2)
const JOINT := Color(0.9, 0.25, 0.3)


func own(n: Node, root: Node) -> void:
	for c in n.get_children():
		c.owner = root
		if c.scene_file_path == "":
			own(c, root)


func save_scene(root: Node, path: String) -> void:
	own(root, root)
	var ps := PackedScene.new()
	var err := ps.pack(root)
	if err == OK:
		err = ResourceSaver.save(ps, path)
	print(path, ": ", error_string(err))
	ps.take_over_path(path)
	root.free()


func save_res(res: Resource, path: String) -> Resource:
	print(path, ": ", error_string(ResourceSaver.save(res, path)))
	res.take_over_path(path)
	return res


# --- Humanoide ---

## Cria um Bone2D. rot em graus (relativa ao pai); o osso aponta para o +x local.
func bone(parent: Node, bone_name: String, pos: Vector2, rot: float, length: float) -> Bone2D:
	var b := Bone2D.new()
	b.name = bone_name
	b.position = pos
	b.rotation_degrees = rot
	b.set_autocalculate_length_and_angle(false)
	b.set_length(length)
	b.set_bone_angle(0.0)
	b.rest = b.transform
	parent.add_child(b)
	return b


func part(b: Bone2D, kind: BoneShape.Kind, length: float, w0: float, w1: float, color: Color,
		z: int, pos := Vector2.ZERO, part_name := "Shape") -> BoneShape:
	var s := BoneShape.new()
	s.name = part_name
	s.kind = kind
	s.length = length
	s.width_start = w0
	s.width_end = w1
	s.color = color
	s.z_index = z
	s.position = pos
	b.add_child(s)
	s.rebuild()
	return s


## Bolinha colorida na articulação (início do osso).
func joint(b: Bone2D, z: int, r := 3.5) -> void:
	var j := BoneShape.new()
	j.name = "Joint"
	j.kind = BoneShape.Kind.ELLIPSE
	j.length = r * 2.0
	j.width_start = r * 2.0
	j.segments = 4
	j.position = Vector2(-r, 0)
	j.color = JOINT
	j.z_index = z
	b.add_child(j)
	j.rebuild()


func dark(c: Color, back: bool) -> Color:
	return c.darkened(0.3) if back else c


## Braço: ombro → antebraço → mão. back = lado de trás (atrás do corpo).
func arm(chest: Bone2D, side: String, back: bool) -> void:
	var z := -3 if back else 3
	var ua := bone(chest, "UpperArm" + side, Vector2(40, -6 if back else 0), 180.0, 52.0)
	part(ua, BoneShape.Kind.CAPSULE, 52, 16, 13, dark(UPPER_ARM, back), z)
	joint(ua, z + 1)
	var fa := bone(ua, "Forearm" + side, Vector2(52, 0), 0.0, 48.0)
	part(fa, BoneShape.Kind.CAPSULE, 48, 13, 10, dark(FOREARM, back), z)
	joint(fa, z + 1)
	var hand := bone(fa, "Hand" + side, Vector2(48, 0), 0.0, 16.0)
	part(hand, BoneShape.Kind.ELLIPSE, 18, 16, 16, dark(HAND, back), z, Vector2(-2, 0))
	joint(hand, z + 1, 3.0)


func leg(hip: Bone2D, side: String, back: bool) -> void:
	var z := -2 if back else 2
	var th := bone(hip, "Thigh" + side, Vector2(0, -5 if back else 3), 180.0, 74.0)
	part(th, BoneShape.Kind.CAPSULE, 74, 22, 17, dark(THIGH, back), z)
	joint(th, z + 1)
	var sh := bone(th, "Shin" + side, Vector2(74, 0), 0.0, 70.0)
	part(sh, BoneShape.Kind.CAPSULE, 70, 16, 12, dark(SHIN, back), z)
	joint(sh, z + 1)
	var ft := bone(sh, "Foot" + side, Vector2(70, 0), -90.0, 28.0)
	part(ft, BoneShape.Kind.FOOT, 30, 12, 12, dark(FOOT, back), z)
	joint(ft, z + 1, 3.0)


func limb(rig: Node, sk: RigSkeleton, limb_name: String, group: String, upper: String, lower: String,
		end: String, flip: bool, keep_end: bool) -> void:
	var l := LimbIK.new()
	l.name = limb_name
	l.limb_name = limb_name
	l.group = group
	l.skeleton = sk
	l.upper_bone = sk.get_node(_path(sk, upper))
	l.lower_bone = sk.get_node(_path(sk, lower))
	l.end_bone = sk.get_node(_path(sk, end))
	l.flip_bend = flip
	l.keep_end_angle = keep_end
	rig.add_child(l)


func _path(sk: Node, bone_name: String) -> NodePath:
	var n := sk.find_child(bone_name, true, false)
	return sk.get_path_to(n)


func build_humanoid() -> void:
	var rig := CharacterRig.new()
	rig.name = "Humanoid"
	var sk := RigSkeleton.new()
	sk.name = "Skeleton"
	rig.add_child(sk)
	# Quadril aponta para cima (-90°); pernas e braços apontam para baixo (180° do pai).
	var hip := bone(sk, "Hip", Vector2.ZERO, -90.0, 20.0)
	part(hip, BoneShape.Kind.BOX, 26, 34, 30, PELVIS, 0, Vector2(-8, 0), "Pelvis")
	var spine := bone(hip, "Spine", Vector2(20, 0), 0.0, 50.0)
	part(spine, BoneShape.Kind.BOX, 54, 30, 34, SPINE, 0, Vector2(-4, 0))
	joint(spine, 1)
	var chest := bone(spine, "Chest", Vector2(50, 0), 0.0, 45.0)
	part(chest, BoneShape.Kind.BOX, 48, 34, 38, CHEST, 0, Vector2(-3, 0))
	joint(chest, 1)
	var neck := bone(chest, "Neck", Vector2(45, 0), 0.0, 16.0)
	part(neck, BoneShape.Kind.CAPSULE, 18, 12, 12, NECK, -1)
	joint(neck, 1)
	var head := bone(neck, "Head", Vector2(16, 0), 0.0, 46.0)
	# No osso da cabeça: +x = para cima, +y = para a frente (o personagem olha para a direita).
	part(head, BoneShape.Kind.ELLIPSE, 46, 40, 40, SKIN, 1)
	part(head, BoneShape.Kind.ELLIPSE, 30, 40, 40, HAIR, 2, Vector2(22, -5), "Hair")
	part(head, BoneShape.Kind.ELLIPSE, 6, 6, 6, Color(0.12, 0.1, 0.15), 3, Vector2(26, 11), "Eye")
	part(head, BoneShape.Kind.ELLIPSE, 8, 7, 7, NECK, 1, Vector2(16, 18), "Nose")
	joint(head, 3)
	arm(chest, "L", true)
	arm(chest, "R", false)
	leg(hip, "L", true)
	leg(hip, "R", false)
	sk.root_bone = hip
	# Limites (graus a partir do descanso). Negativo = anti-horário = para a frente.
	var lim: Dictionary[StringName, Vector2] = {
		&"Hip": Vector2(-40, 40), &"Spine": Vector2(-30, 45), &"Chest": Vector2(-25, 35),
		&"Neck": Vector2(-30, 30), &"Head": Vector2(-35, 35),
	}
	for s in ["L", "R"]:
		lim[StringName("UpperArm" + s)] = Vector2(-180, 60)
		lim[StringName("Forearm" + s)] = Vector2(-150, 5)
		lim[StringName("Hand" + s)] = Vector2(-60, 60)
		lim[StringName("Thigh" + s)] = Vector2(-120, 45)
		lim[StringName("Shin" + s)] = Vector2(-5, 150)
		lim[StringName("Foot" + s)] = Vector2(-50, 40)
	sk.joint_limits = lim
	var anim := RigAnimator.new()
	anim.name = "Animator"
	rig.add_child(anim)
	# Membros com IK. Joelho dobra para a frente; cotovelo, para trás.
	limb(rig, sk, "ArmR", "arms", "UpperArmR", "ForearmR", "HandR", true, false)
	limb(rig, sk, "ArmL", "arms", "UpperArmL", "ForearmL", "HandL", true, false)
	limb(rig, sk, "LegR", "legs", "ThighR", "ShinR", "FootR", false, true)
	limb(rig, sk, "LegL", "legs", "ThighL", "ShinL", "FootL", false, true)
	anim.skeleton = sk
	var limbs: Array[LimbIK] = []
	for c in rig.get_children():
		if c is LimbIK:
			limbs.append(c)
	anim.limbs = limbs
	var poses: Array[RigPose] = []
	for p in ["idle", "crouch", "raise_arm"]:
		poses.append(load(H + "poses/" + p + ".tres"))
	anim.poses = poses
	var motions: Array[RigMotion] = []
	for m in ["walk", "wave", "reach_arm", "reach_leg"]:
		motions.append(load(H + "motions/" + m + ".tres"))
	anim.motions = motions
	anim.default_pose = "Neutra"
	rig.skeleton = sk
	rig.animator = anim
	save_scene(rig, H + "humanoid.tscn")


# --- Poses e movimentos ---

func pose(file: String, pose_name: String, angles: Dictionary, root_offset := Vector2.ZERO) -> void:
	var p := RigPose.new()
	p.pose_name = pose_name
	var typed: Dictionary[StringName, float] = {}
	for k: String in angles:
		typed[StringName(k)] = float(angles[k])
	p.angles = typed
	p.root_offset = root_offset
	save_res(p, H + "poses/" + file + ".tres")


func make_poses() -> void:
	var idle := {"UpperArmR": 8, "ForearmR": -12, "UpperArmL": -6, "ForearmL": -10,
		"ShinR": 3, "ShinL": 3, "FootR": -3, "FootL": -3}
	pose("idle", "Neutra", idle)
	# Coxa à frente, canela para trás, pé reto (soma da perna = 0) e quadril mais baixo.
	pose("crouch", "Agachar", {"ThighR": -80, "ShinR": 120, "FootR": -40, "ThighL": -74, "ShinL": 116, "FootL": -42,
		"Spine": 25, "Chest": 10, "Neck": -15, "Head": -15,
		"UpperArmR": -70, "ForearmR": -30, "UpperArmL": -55, "ForearmL": -35}, Vector2(-22, 76))
	var raise := idle.duplicate()
	raise.merge({"UpperArmR": -170, "ForearmR": -5, "HandR": -5, "Chest": -4, "Head": -8}, true)
	pose("raise_arm", "Braço levantado", raise)


func make_motions() -> void:
	var w := WalkMotion.new()
	w.motion_name = "Caminhada"
	save_res(w, H + "motions/walk.tres")
	var wave := WaveMotion.new()
	wave.motion_name = "Aceno"
	save_res(wave, H + "motions/wave.tres")
	var ra := ReachMotion.new()
	ra.motion_name = "Braço com IK"
	ra.limb = &"ArmR"
	var arm_ik: Array[StringName] = [&"ArmR"]
	ra.uses_ik = arm_ik
	ra.center = Vector2(70, -150)
	ra.radius = Vector2(40, 30)
	save_res(ra, H + "motions/reach_arm.tres")
	var rl := ReachMotion.new()
	rl.motion_name = "Perna com IK"
	rl.limb = &"LegR"
	var leg_ik: Array[StringName] = [&"LegR"]
	rl.uses_ik = leg_ik
	rl.center = Vector2(45, 115)
	rl.radius = Vector2(30, 18)
	rl.frequency = 0.6
	save_res(rl, H + "motions/reach_leg.tres")


# --- Demo ---

# min_width > 0: rótulo de linha (HBox), sem quebra e com largura fixa.
func label(parent: Node, text: String, size := 14, color := Color(0.9, 0.9, 1.0), min_width := 0.0) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	if min_width > 0.0:
		l.custom_minimum_size = Vector2(min_width, 0)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	else:
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	parent.add_child(l)
	return l


func unique(n: Node, node_name: String) -> Node:
	n.name = node_name
	n.unique_name_in_owner = true
	return n


func section(parent: Node, title: String) -> VBoxContainer:
	parent.add_child(HSeparator.new())
	label(parent, title, 15, Color(1.0, 0.85, 0.4))
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 4)
	parent.add_child(v)
	return v


func check(parent: Node, node_name: String, text: String) -> CheckButton:
	var c := unique(CheckButton.new(), node_name) as CheckButton
	c.text = text
	c.focus_mode = Control.FOCUS_NONE
	parent.add_child(c)
	return c


func button(parent: Node, node_name: String, text: String) -> Button:
	var b := unique(Button.new(), node_name) as Button
	b.text = text
	b.focus_mode = Control.FOCUS_NONE
	parent.add_child(b)
	return b


func build_ui(canvas: CanvasLayer) -> Control:
	var ui := Control.new()
	ui.name = "RigDemoUI"
	ui.set_script(load("res://demo/rig_demo_ui.gd"))
	ui.set_anchors_preset(Control.PRESET_FULL_RECT)
	ui.mouse_filter = Control.MOUSE_FILTER_IGNORE
	canvas.add_child(ui)
	var panel := PanelContainer.new()
	panel.name = "Panel"
	panel.set_anchors_preset(Control.PRESET_RIGHT_WIDE)
	panel.offset_left = -380
	ui.add_child(panel)
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	panel.add_child(scroll)
	var margin := MarginContainer.new()
	margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for side in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 12)
	scroll.add_child(margin)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 6)
	margin.add_child(v)
	label(v, "Rig 2D", 22, Color.WHITE)
	label(v, "Skeleton2D + Bone2D + IK nativa", 12, Color(0.7, 0.7, 0.8))

	var j := section(v, "Articulação")
	var opt := unique(OptionButton.new(), "JointSelect") as OptionButton
	opt.focus_mode = Control.FOCUS_NONE
	j.add_child(opt)
	var row := HBoxContainer.new()
	j.add_child(row)
	var slider := unique(HSlider.new(), "AngleSlider") as HSlider
	slider.min_value = -180
	slider.max_value = 180
	slider.step = 1
	slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	slider.focus_mode = Control.FOCUS_NONE
	row.add_child(slider)
	unique(label(row, "0°", 13, Color(0.9, 0.9, 1.0), 52.0), "AngleValue")
	unique(label(j, "", 12, Color(0.75, 0.8, 0.9)), "JointStatus")
	button(j, "ResetManual", "Zerar ajustes")

	var s := section(v, "Esqueleto")
	check(s, "ShowSkeleton", "Mostrar ossos (H)")

	var ik := section(v, "IK")
	check(ik, "IKArms", "IK dos braços")
	check(ik, "IKLegs", "IK das pernas")
	unique(label(ik, "", 12, Color(0.75, 0.8, 0.9)), "IKStatus")

	var p := section(v, "Poses")
	var pflow := unique(HFlowContainer.new(), "PoseButtons") as HFlowContainer
	p.add_child(pflow)
	var trow := HBoxContainer.new()
	p.add_child(trow)
	label(trow, "Transição", 12, Color(0.9, 0.9, 1.0), 64.0).horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	var ts := unique(HSlider.new(), "TransitionSlider") as HSlider
	ts.min_value = 0.05
	ts.max_value = 1.5
	ts.step = 0.05
	ts.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ts.focus_mode = Control.FOCUS_NONE
	trow.add_child(ts)
	unique(label(trow, "0.4 s", 12, Color(0.9, 0.9, 1.0), 48.0), "TransitionValue")
	var bar := unique(ProgressBar.new(), "TransitionBar") as ProgressBar
	bar.max_value = 1.0
	bar.show_percentage = false
	bar.custom_minimum_size = Vector2(0, 6)
	p.add_child(bar)
	unique(label(p, "", 12, Color(0.75, 0.8, 0.9)), "PoseStatus")

	var a := section(v, "Animações")
	var aflow := unique(HFlowContainer.new(), "MotionButtons") as HFlowContainer
	a.add_child(aflow)
	var arow := HBoxContainer.new()
	a.add_child(arow)
	button(arow, "StopMotion", "Parar")
	button(arow, "RestartMotion", "Reiniciar")
	var pause := button(arow, "PauseMotion", "Pausar")
	pause.toggle_mode = true
	unique(label(a, "", 12, Color(0.75, 0.8, 0.9)), "MotionStatus")

	var h := section(v, "Teclas")
	label(h, "Clique numa articulação: seleciona\nW/S ou ↑/↓: articulação anterior/próxima\nQ/E ou ←/→: girar a selecionada\nArraste os alvos (cruz vermelha) com a IK ligada\nH: ossos   F11: tela cheia", 12, Color(0.8, 0.8, 0.9))
	return ui


func build_demo() -> void:
	var root := Node2D.new()
	root.name = "RigDemo"
	# Cenário com z baixo: as partes de trás do boneco usam z negativo.
	var scenery := Node2D.new()
	scenery.name = "Scenery"
	scenery.z_index = -10
	root.add_child(scenery)
	# Folga para os lados, porque a janela abre maximizada (aspect expand).
	var bg := ColorRect.new()
	bg.name = "Background"
	bg.color = Color(0.11, 0.12, 0.17)
	bg.position = Vector2(-1000, -600)
	bg.size = Vector2(3280, 1920)
	scenery.add_child(bg)
	var floor_rect := ColorRect.new()
	floor_rect.name = "Floor"
	floor_rect.color = Color(0.17, 0.19, 0.25)
	floor_rect.position = Vector2(-1000, 556)
	floor_rect.size = Vector2(3280, 764)
	scenery.add_child(floor_rect)
	var line := ColorRect.new()
	line.name = "FloorLine"
	line.color = Color(0.35, 0.38, 0.5)
	line.position = Vector2(-1000, 556)
	line.size = Vector2(3280, 2)
	scenery.add_child(line)
	var hum := (load(H + "humanoid.tscn") as PackedScene).instantiate(PackedScene.GEN_EDIT_STATE_INSTANCE) as CharacterRig
	hum.position = Vector2(450, 400)
	root.add_child(hum)
	var view := RigDebugView.new()
	view.name = "DebugView"
	view.rig = hum
	root.add_child(view)
	var ctrl := RigController.new()
	ctrl.name = "Controller"
	ctrl.rig = hum
	ctrl.debug_view = view
	root.add_child(ctrl)
	var canvas := CanvasLayer.new()
	canvas.name = "UI"
	root.add_child(canvas)
	var ui := build_ui(canvas)
	ui.set("rig", hum)
	ui.set("controller", ctrl)
	save_scene(root, "res://demo/rig_demo.tscn")


func _init() -> void:
	make_poses()
	make_motions()
	build_humanoid()
	build_demo()
	quit()
