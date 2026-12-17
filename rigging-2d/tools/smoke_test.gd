extends SceneTree
# Teste rápido da demo: hierarquia, limites, poses, movimentos, IK e controles.
# godot --headless --path . -s res://tools/smoke_test.gd

var _fails := 0
var _passes := 0
var demo: Node
var rig: CharacterRig
var sk: RigSkeleton
var anim: RigAnimator
var ctrl: RigController
var view: RigDebugView


func ok(cond: bool, msg: String) -> void:
	if cond:
		_passes += 1
	else:
		_fails += 1
		printerr("FALHOU: ", msg)


func frames(n: int) -> void:
	for i in n:
		await process_frame


func seconds(t: float) -> void:
	var end := Time.get_ticks_msec() + int(t * 1000.0)
	while Time.get_ticks_msec() < end:
		await process_frame


func _initialize() -> void:
	# Sob -s o autoload ScreenMode não existe; a demo não depende dele.
	demo = (load("res://demo/rig_demo.tscn") as PackedScene).instantiate()
	root.add_child(demo)
	rig = demo.get_node("Humanoid") as CharacterRig
	view = demo.get_node("DebugView") as RigDebugView
	ctrl = demo.get_node("Controller") as RigController
	sk = rig.skeleton
	anim = rig.animator
	await frames(5)

	test_hierarchy()
	test_limits()
	await test_poses()
	await test_motion()
	await test_ik()
	await test_motion_ik()
	await test_manual()
	await test_controller()

	print("smoke_test: %d ok, %d falhas" % [_passes, _fails])
	quit(1 if _fails > 0 else 0)


func test_hierarchy() -> void:
	var names := sk.bone_names()
	var expected: Array[StringName] = [&"Hip", &"Spine", &"Chest", &"Neck", &"Head",
		&"UpperArmL", &"ForearmL", &"HandL", &"UpperArmR", &"ForearmR", &"HandR",
		&"ThighL", &"ShinL", &"FootL", &"ThighR", &"ShinR", &"FootR"]
	ok(names.size() == expected.size(), "número de ossos: %d" % names.size())
	for b in expected:
		ok(names.has(b), "osso %s existe" % b)
	ok(sk.find_rig_bone(&"Head").get_parent() == sk.find_rig_bone(&"Neck"), "Head é filho de Neck")
	ok(sk.find_rig_bone(&"ForearmR").get_parent() == sk.find_rig_bone(&"UpperArmR"), "ForearmR é filho de UpperArmR")
	ok(sk.find_rig_bone(&"FootL").get_parent() == sk.find_rig_bone(&"ShinL"), "FootL é filho de ShinL")
	ok(sk.find_rig_bone(&"UpperArmL").get_parent() == sk.find_rig_bone(&"Chest"), "braço preso ao peito")
	ok(sk.find_rig_bone(&"ThighR").get_parent() == sk.find_rig_bone(&"Hip"), "coxa presa ao quadril")
	ok(rig.limbs.size() == 4, "4 membros com IK")
	ok(rig.limbs_in_group(&"arms").size() == 2 and rig.limbs_in_group(&"legs").size() == 2, "grupos arms/legs")
	ok(anim.pose_names().size() >= 3, "3 poses")
	ok(anim.motion_names().size() >= 4, "4 movimentos")


func test_limits() -> void:
	ok(is_equal_approx(sk.clamp_offset(&"ShinR", 500.0), 150.0), "limite do joelho (máx 150)")
	ok(is_equal_approx(sk.clamp_offset(&"ShinR", -90.0), -5.0), "joelho não dobra para trás")
	ok(is_equal_approx(sk.clamp_offset(&"Neck", 10.0), 10.0), "dentro do limite fica igual")


func test_poses() -> void:
	var finished := [false]
	var cb := func(_p: RigPose) -> void: finished[0] = true
	anim.transition_finished.connect(cb)
	var before := sk.get_offset(&"ThighR")
	rig.play_pose("Agachar", 0.3)
	ok(anim.is_transitioning(), "transição começou")
	await frames(3)
	var mid := sk.get_offset(&"ThighR")
	ok(mid < before and mid > -80.0, "meio da transição é intermediário (%.1f)" % mid)
	await seconds(0.45)
	ok(finished[0], "transition_finished emitido")
	ok(absf(sk.get_offset(&"ThighR") - -80.0) < 0.5, "chegou na pose Agachar (%.1f)" % sk.get_offset(&"ThighR"))
	ok(sk.get_root_offset().y > 50.0, "quadril desceu no agachamento")
	anim.transition_finished.disconnect(cb)
	rig.play_pose("Neutra", 0.2)
	await seconds(0.3)
	ok(absf(sk.get_offset(&"ThighR")) < 0.5, "voltou à Neutra")


func test_motion() -> void:
	var started := [false]
	var stopped := [false]
	var c1 := func(_m: RigMotion) -> void: started[0] = true
	var c2 := func(_m: RigMotion) -> void: stopped[0] = true
	anim.motion_started.connect(c1)
	anim.motion_stopped.connect(c2)
	rig.play_motion("Caminhada")
	ok(started[0] and anim.is_motion_playing(), "caminhada começou")
	await seconds(0.5)
	var a := sk.get_offset(&"ThighR")
	await seconds(0.3)
	var b := sk.get_offset(&"ThighR")
	ok(absf(a - b) > 2.0, "caminhada mexe a coxa (%.1f → %.1f)" % [a, b])
	anim.set_motion_paused(true)
	await frames(2)
	var p1 := sk.get_offset(&"ThighR")
	await seconds(0.2)
	ok(absf(sk.get_offset(&"ThighR") - p1) < 0.01, "pausa congela o movimento")
	anim.set_motion_paused(false)
	anim.restart_motion()
	ok(is_zero_approx(anim.motion_time), "reiniciar zera o tempo")
	await seconds(0.3)
	rig.stop_motion()
	ok(not anim.is_motion_playing(), "parar começa o fade")
	await frames(2)
	ok(not stopped[0], "fade não termina na hora")
	await seconds(anim.motion_fade + 0.2)
	ok(stopped[0] and anim.current_motion == null, "motion_stopped no fim do fade")
	ok(absf(sk.get_offset(&"ThighR")) < 0.5, "voltou à pose base")
	anim.motion_started.disconnect(c1)
	anim.motion_stopped.disconnect(c2)


func test_ik() -> void:
	var leg := rig.get_limb(&"LegR")
	var foot := sk.find_rig_bone(&"FootR")
	var eff := leg.effector_position()
	rig.set_ik_group(&"legs", true)
	ok(leg.ik_enabled and rig.is_ik_group_enabled(&"legs"), "IK das pernas ligada")
	ok(leg.global_position.distance_to(eff) < 0.01, "alvo encaixa na ponta (sem salto)")
	ok(sk.is_ik_controlled(&"ThighR") and sk.is_ik_controlled(&"ShinR"), "ossos marcados como IK")
	await frames(3)
	ok(leg.effector_position().distance_to(eff) < 0.5, "ligar IK não mexe a perna")
	var foot_angle := foot.global_rotation
	# Move o alvo para a frente e para cima (dentro do alcance).
	leg.global_position = eff + Vector2(40, -40)
	await frames(3)
	ok(leg.is_in_reach(), "alvo no alcance")
	ok(leg.effector_position().distance_to(leg.global_position) < 1.0, "pé segue o alvo (%.2f)" % leg.effector_position().distance_to(leg.global_position))
	ok(absf(angle_difference(foot.global_rotation, foot_angle)) < 0.01, "pé mantém o ângulo (keep_end_angle)")
	var knee := sk.find_rig_bone(&"ShinR").global_position
	var hip := leg.root_position()
	var mid := (hip + leg.global_position) * 0.5
	ok(knee.x > mid.x, "joelho dobra para a frente")
	# Fora do alcance: estica, sem erro.
	leg.global_position = leg.root_position() + Vector2(0, 400)
	await frames(2)
	ok(not leg.is_in_reach(), "fora do alcance detectado")
	# Braço: cotovelo para trás/baixo.
	var arm := rig.get_limb(&"ArmR")
	rig.set_ik_group(&"arms", true)
	arm.global_position = arm.root_position() + Vector2(60, -30)
	await frames(3)
	ok(arm.effector_position().distance_to(arm.global_position) < 1.0, "mão segue o alvo")
	var elbow := sk.find_rig_bone(&"ForearmR").global_position
	var amid := (arm.root_position() + arm.global_position) * 0.5
	ok(elbow.y > amid.y, "cotovelo dobra para baixo")
	# Desligar: volta suave para a pose (dobra a perna antes).
	leg.global_position = eff + Vector2(40, -40)
	await frames(3)
	rig.set_ik_group(&"legs", false)
	rig.set_ik_group(&"arms", false)
	ok(not sk.is_ik_controlled(&"ThighR"), "IK desligada libera os ossos")
	await frames(2)
	ok(absf(sk.get_offset(&"ThighR")) > 1.0, "volta não é instantânea (%.1f)" % sk.get_offset(&"ThighR"))
	await seconds(anim.transition_time + 0.2)
	var base_arm := anim.current_pose.get_angle(&"UpperArmR")
	ok(absf(sk.get_offset(&"ThighR")) < 0.5 and absf(sk.get_offset(&"UpperArmR") - base_arm) < 0.5, "voltou à pose após desligar a IK (%.1f, %.1f)" % [sk.get_offset(&"ThighR"), sk.get_offset(&"UpperArmR")])


func test_motion_ik() -> void:
	var arm := rig.get_limb(&"ArmR")
	rig.play_motion("Braço com IK")
	ok(arm.ik_enabled, "movimento liga a IK do braço sozinho")
	await seconds(0.4)
	var a := arm.global_position
	await seconds(0.3)
	ok(a.distance_to(arm.global_position) > 3.0, "alvo do braço se move")
	ok(arm.effector_position().distance_to(arm.global_position) < 1.5, "mão acompanha o alvo")
	rig.stop_motion()
	await seconds(anim.motion_fade + 0.2)
	ok(not arm.ik_enabled, "IK desliga quando o movimento acaba")
	# Se a IK já estava ligada, o movimento não a desliga.
	rig.set_ik_group(&"arms", true)
	rig.play_motion("Braço com IK")
	await seconds(0.2)
	rig.stop_motion()
	await seconds(anim.motion_fade + 0.2)
	ok(arm.ik_enabled, "IK ligada à mão continua ligada")
	rig.set_ik_group(&"arms", false)
	await seconds(anim.transition_time + 0.1)


func test_manual() -> void:
	anim.set_manual_offset(&"Neck", 20.0)
	await frames(2)
	ok(absf(sk.get_offset(&"Neck") - 20.0) < 0.5, "ajuste manual soma à pose")
	anim.set_manual_offset(&"Neck", 200.0)
	await frames(2)
	ok(absf(sk.get_offset(&"Neck") - 30.0) < 0.5, "ajuste manual respeita o limite")
	anim.clear_manual_offsets()
	await frames(2)
	ok(absf(sk.get_offset(&"Neck")) < 0.5, "zerar ajustes")


func test_controller() -> void:
	var sel := [&""]
	var cb := func(b: StringName) -> void: sel[0] = b
	ctrl.selection_changed.connect(cb)
	ctrl.select_bone(&"Hip")
	ctrl.select_step(1)
	ok(ctrl.selected_bone == sk.bone_names()[1] and sel[0] == ctrl.selected_bone, "select_step avança")
	ctrl.select_step(-2)
	ok(ctrl.selected_bone == sk.bone_names()[-1], "select_step dá a volta")
	ok(view.selected_bone == ctrl.selected_bone, "debug view mostra a seleção")
	ctrl.select_bone(&"ForearmR")
	ctrl.rotate_selected(-30.0)
	ctrl.rotate_selected(-10.0)
	ok(is_equal_approx(ctrl.get_selected_offset(), -40.0), "rotate_selected acumula")
	await frames(2)
	var base_fa := anim.current_pose.get_angle(&"ForearmR")
	ok(absf(sk.get_offset(&"ForearmR") - (base_fa - 40.0)) < 0.5, "antebraço girou (%.1f, base %.1f)" % [sk.get_offset(&"ForearmR"), base_fa])
	ctrl.clear_manual()
	ok(is_zero_approx(ctrl.get_selected_offset()), "clear_manual")
	ctrl.set_ik_group(&"arms", true)
	ok(ctrl.selected_is_ik(), "antebraço preso pela IK")
	ctrl.set_ik_group(&"arms", false)
	ctrl.set_skeleton_visible(false)
	ok(not ctrl.is_skeleton_visible() and not view.show_bones, "esconde os ossos")
	ctrl.set_skeleton_visible(true)
	ok(view.show_bones, "mostra os ossos")
	ctrl.select_bone(&"NaoExiste")
	ok(ctrl.selected_bone == &"ForearmR", "nome inválido é ignorado")
	ctrl.selection_changed.disconnect(cb)
	await frames(2)
