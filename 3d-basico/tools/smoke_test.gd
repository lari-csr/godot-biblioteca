extends SceneTree
# Teste automático: simula os controles na fase de teste e confere o resultado.
# godot --headless --path . -s res://tools/smoke_test.gd

var lvl: Node
var p: Player3D
var rig: CameraRig
var fails := 0
var heard := {}  ## sons que tocaram (sinal Sfx.played)


func check(ok: bool, msg: String) -> void:
	print(("  ok   " if ok else "  FALHA ") + msg)
	if not ok:
		fails += 1


func frames(n: int) -> void:
	for i in n:
		await physics_frame


func seconds(s: float) -> void:
	await frames(int(s * Engine.physics_ticks_per_second))


func place(pos: Vector3, yaw_deg := 0.0) -> void:
	for a in ["move_forward", "run", "crouch", "jump"]:
		Input.action_release(a)
	p.global_position = pos
	p.velocity = Vector3.ZERO
	rig.yaw_node.rotation.y = deg_to_rad(yaw_deg)
	await frames(20)  # assenta no chão e espera o agachar desfazer


func walk(s: float, extra: Array[String] = []) -> void:
	Input.action_press("move_forward")
	for a in extra:
		Input.action_press(a)
	await seconds(s)
	Input.action_release("move_forward")


func max_vy(n: int) -> float:
	var best := -INF
	for i in n:
		await physics_frame
		best = maxf(best, p.velocity.y)
	return best


## Simula um aperto de verdade (gera evento, chega no _unhandled_input).
func tap(action: String) -> void:
	var ev := InputEventAction.new()
	ev.action = action
	ev.pressed = true
	Input.parse_input_event(ev)
	await frames(2)
	ev = InputEventAction.new()
	ev.action = action
	ev.pressed = false
	Input.parse_input_event(ev)
	await frames(2)


func aim(yaw_deg: float, pitch_deg: float) -> void:
	rig.yaw_node.rotation.y = deg_to_rad(yaw_deg)
	rig.pitch_node.rotation.x = deg_to_rad(pitch_deg)
	await frames(3)


## Mira a câmera (1ª pessoa) num ponto do mundo.
func aim_at(pos: Vector3) -> void:
	var d := pos - rig.camera.global_position
	await aim(rad_to_deg(atan2(-d.x, -d.z)), rad_to_deg(atan2(d.y, Vector2(d.x, d.z).length())))


func _initialize() -> void:
	lvl = (load("res://level/test_level.tscn") as PackedScene).instantiate()
	root.add_child(lvl)
	p = lvl.get_node("Player")
	rig = p.get_node("CameraRig")
	root.get_node("Sfx").played.connect(func(id: StringName) -> void: heard[id] = true)
	await frames(30)
	check(p.is_on_floor(), "nasce no chão")

	print("andar relativo à câmera")
	await place(Vector3(0, 0.1, 4), 90.0)
	await walk(1.0)
	check(p.global_position.x < -3.0 and absf(p.global_position.z - 4) < 0.2,
		"câmera 90°: frente = -X (x=%.2f)" % p.global_position.x)
	check(absf(angle_difference(p.model.rotation.y, PI / 2)) < 0.1, "modelo virou para onde anda")
	await place(Vector3(0, 0.1, 4))
	await walk(1.0)
	check(absf(Vector2(p.velocity.x, p.velocity.z).length() - p.walk_speed) < 0.2, "velocidade andando")
	await place(Vector3(0, 0.1, 4))
	await walk(1.0, ["run"])
	check(absf(Vector2(p.velocity.x, p.velocity.z).length() - p.run_speed) < 0.2, "velocidade correndo")

	print("pulo")
	await place(Vector3(0, 0.1, 4))
	var y0 := p.global_position.y
	var top := y0
	Input.action_press("jump")
	for i in 40:
		await physics_frame
		top = maxf(top, p.global_position.y)
	Input.action_release("jump")
	check(absf(top - y0 - p.jump_height) < 0.12, "altura do pulo segurando = %.2f m" % (top - y0))
	await place(Vector3(0, 0.1, 4))
	top = y0
	Input.action_press("jump")
	await frames(4)
	Input.action_release("jump")
	for i in 40:
		await physics_frame
		top = maxf(top, p.global_position.y)
	check(top - y0 < p.jump_height * 0.7, "pulo curto ao soltar cedo = %.2f m" % (top - y0))
	# tempo de subida x queda
	await place(Vector3(0, 0.1, 4))
	Input.action_press("jump")
	var up_frames := 0
	var down_frames := 0
	await frames(3)
	while not p.is_on_floor() and up_frames + down_frames < 200:
		if p.velocity.y > 0.0:
			up_frames += 1
		else:
			down_frames += 1
		await physics_frame
	Input.action_release("jump")
	check(down_frames < up_frames, "queda mais rápida que subida (%d x %d quadros)" % [down_frames, up_frames])

	print("coyote time e buffer")
	await place(Vector3(7, 1.3, -5))
	Input.action_press("move_forward")
	while p.is_on_floor():
		await physics_frame
	await frames(3)
	Input.action_press("jump")
	check(await max_vy(4) > 1.0, "pula 3 quadros depois de sair da borda")
	Input.action_release("jump")
	Input.action_release("move_forward")
	await place(Vector3(7, 1.3, -5))
	Input.action_press("move_forward")
	while p.is_on_floor():
		await physics_frame
	await frames(10)
	Input.action_press("jump")
	check(await max_vy(3) <= 0.0, "não pula 10 quadros depois (coyote acabou)")
	Input.action_release("jump")
	Input.action_release("move_forward")
	await place(Vector3(0, 0.1, 4))
	Input.action_press("jump")
	await frames(30)
	Input.action_release("jump")
	while p.velocity.y > 0.0 or p.global_position.y > 0.3:
		await physics_frame
	Input.action_press("jump")  # aperta pouco antes de tocar o chão
	await frames(1)
	Input.action_release("jump")
	await frames(10)
	check(p.global_position.y > 0.2, "buffer: pulo apertado antes de cair vale")

	print("degraus e rampas")
	await place(Vector3(7, 0.1, 2))
	await walk(2.0)
	check(p.global_position.y > 1.15 and p.global_position.z < -3.0, "sobe a escada de 0,2 m (y=%.2f)" % p.global_position.y)
	await place(Vector3(11.5, 0.1, 1.5))
	await walk(0.7)
	check(p.global_position.y > 0.25, "sobe degrau de 0,3 m (y=%.2f)" % p.global_position.y)
	await place(Vector3(14.5, 0.1, 1.5))
	await walk(1.5)
	check(p.global_position.y < 0.1 and p.global_position.z > 0.0, "degrau de 0,5 m bloqueia")
	await place(Vector3(-7.5, 0.1, 1.5))
	await walk(1.4)
	check(p.global_position.y > 1.5, "sobe rampa 20° (y=%.2f)" % p.global_position.y)
	await place(Vector3(-11.5, 0.1, 1.5))
	await walk(1.0)
	check(p.global_position.y > 1.5, "sobe rampa 35° (y=%.2f)" % p.global_position.y)
	await place(Vector3(-15.5, 0.1, 1.5))
	await walk(1.5)
	check(p.global_position.y < 1.0, "não sobe rampa 55° (y=%.2f)" % p.global_position.y)
	await place(Vector3(-7.5, 2.3, -5.0))
	await seconds(1.0)
	check(p.global_position.distance_to(Vector3(-7.5, 0, -5)) < 2.5 and p.is_on_floor(), "para parado na rampa sem escorregar")

	print("agachar")
	await place(Vector3(0, 0.1, -8))
	await walk(1.5)
	check(p.global_position.z > -10.0, "em pé não entra no túnel")
	await place(Vector3(0, 0.1, -8))
	await walk(1.5, ["crouch"])
	check(p.global_position.z < -10.5 and p.is_crouched(), "agachado entra no túnel")
	Input.action_release("crouch")
	await frames(5)
	check(p.is_crouched(), "não levanta embaixo do teto")
	await place(Vector3(0, 0.1, 4))
	check(not p.is_crouched(), "levanta fora do túnel")

	print("câmera")
	await place(Vector3(0, 0.1, 14.5))
	await frames(10)
	var cam := rig.camera
	check(cam.global_position.z < 15.75, "câmera não atravessa a parede (z=%.2f)" % cam.global_position.z)
	await place(Vector3(0, 0.1, 4))
	await frames(10)
	check(rig.spring_arm.get_hit_length() > 3.5, "câmera livre na distância cheia")
	check(cam.get_cull_mask_value(2), "corpo visível na 3ª pessoa")
	rig.set_first_person(true)
	await seconds(0.5)
	check(rig.spring_arm.spring_length == 0.0 and not cam.get_cull_mask_value(2), "1ª pessoa: câmera nos olhos, corpo oculto")
	rig.yaw_node.rotation.y = deg_to_rad(-90.0)
	await frames(2)
	check(absf(angle_difference(p.model.rotation.y, deg_to_rad(-90.0))) < 0.01, "1ª pessoa: corpo segue a câmera")
	rig.set_first_person(false)
	await seconds(0.5)
	check(rig.spring_arm.spring_length == rig.distance and cam.get_cull_mask_value(2), "volta para 3ª pessoa")

	print("cair do mapa")
	p.global_position = Vector3(0, -20, 0)
	await frames(2)
	check(p.global_position.distance_to(lvl.get_node("Spawn").global_position) < 0.5, "volta ao início")

	await test_physics_and_interaction()
	await test_mechanisms()
	await test_platforms_and_trigger()
	await test_enemies()
	await test_environment()
	await test_camera_feel()
	await test_navigation_changes()
	await test_enemy_jump_and_avoid()
	await test_pause_and_save()
	test_sounds()

	print("FIM: %d falha(s)" % fails)
	quit(1 if fails > 0 else 0)


func test_physics_and_interaction() -> void:
	print("empurrar, pegar e arremessar")
	var heavy := lvl.get_node("Objetos/CaixaPesada") as RigidBody3D
	var z0 := heavy.global_position.z
	await place(Vector3(20, 0.1, z0 + 1.6))
	await walk(1.2)
	check(heavy.global_position.z < z0 - 1.0, "empurra a caixa pesada (%.2f m)" % (z0 - heavy.global_position.z))
	var inter := p.interactor
	rig.set_first_person(true, true)
	var crate := lvl.get_node("Objetos/Caixa1") as RigidBody3D
	await place(crate.global_position + Vector3(0, 0, 1.6))
	await aim(0, -35)
	check(inter._target == crate, "mira na caixa mostra Pegar")
	await tap("interact")
	check(inter.is_holding(), "E pega a caixa")
	await seconds(0.5)
	var hold := p.camera_target.global_position + (-rig.camera.global_basis.z) * inter.hold_distance
	check(crate.global_position.distance_to(hold) < 0.4, "caixa fica na frente da câmera")
	await tap("attack")
	check(not inter.is_holding() and crate.linear_velocity.length() > 5.0, "clique arremessa (%.1f m/s)" % crate.linear_velocity.length())
	var heavy_target := inter._find_target()
	check(heavy_target != heavy, "caixa pesada não é carregável")
	await aim(0, -20)


func test_mechanisms() -> void:
	print("portas, alavanca, botão e placa")
	var door_e := lvl.get_node("Mecanismos/PortaE") as Door3D
	await place(Vector3(28.3, 0.1, -6), -90)
	await aim(-90, 0)
	await tap("interact")
	await seconds(0.8)
	check(door_e.is_open and absf(door_e.leaf.rotation.y - deg_to_rad(100)) < 0.05, "E abre a porta")
	await aim_at(door_e.interactable.global_position)  # a porta girou: mira nela de novo
	await tap("interact")
	await seconds(0.8)
	check(not door_e.is_open and absf(door_e.leaf.rotation.y) < 0.05, "E fecha a porta")
	var door_l := lvl.get_node("Mecanismos/PortaAlavanca") as Door3D
	await place(Vector3(27, 0.1, 3.2))
	await aim(0, -45)
	check(p.interactor._target is Interactable, "mira na alavanca")
	await tap("interact")
	await seconds(0.7)
	check(door_l.is_open, "alavanca abre a porta trancada")
	check(not door_l.interactable.enabled, "porta trancada não abre com E")
	await tap("interact")
	check(not door_l.is_open, "alavanca de novo fecha")
	var door_p := lvl.get_node("Mecanismos/PortaPlaca") as Door3D
	var plate := lvl.get_node("Mecanismos/Placa") as PressurePlate
	var heavy := lvl.get_node("Objetos/CaixaPesada") as RigidBody3D
	heavy.global_position = plate.global_position + Vector3(0, 0.7, 0)
	heavy.linear_velocity = Vector3.ZERO
	await seconds(0.8)
	check(plate.is_pressed and door_p.is_open, "caixa pesada na placa abre a porta")
	heavy.global_position = Vector3(20, 0.7, 2)
	await seconds(0.5)
	check(not plate.is_pressed and not door_p.is_open, "tirou a caixa: porta fecha")
	var crate := lvl.get_node("Objetos/Caixa2") as RigidBody3D
	crate.global_position = plate.global_position + Vector3(0, 0.5, 0)
	await seconds(0.6)
	check(not plate.is_pressed, "caixa leve (3 kg) não aperta a placa")
	crate.global_position = Vector3(23, 0.4, -3)
	await place(plate.global_position + Vector3(0, 0.1, 0))
	await frames(5)
	check(plate.is_pressed, "jogador aperta a placa")
	var before: int = lvl._spawned.size()
	await place(Vector3(28.3, 0.1, -9), -90)
	await aim(-90, -5)
	await tap("interact")
	check(lvl._spawned.size() == before + 1, "botão solta uma caixa")
	rig.set_first_person(false, true)
	await aim(0, -20)


func test_platforms_and_trigger() -> void:
	print("plataformas móveis e área de evento")
	var elev := lvl.get_node("Plataformas/Elevador") as MovingPlatform
	await place(elev.global_position + Vector3(0, 0.4, 0))
	var top := 0.0
	for i in 300:
		await physics_frame
		top = maxf(top, p.global_position.y)
	check(top > 4.0, "elevador leva o jogador para cima (y=%.2f)" % top)
	var mover := lvl.get_node("Plataformas/VaiVolta") as MovingPlatform
	await place(mover.global_position + Vector3(0, 0.4, 0))
	var pz := p.global_position.z
	var mz := mover.global_position.z
	await seconds(1.5)
	var dp := p.global_position.z - pz
	var dm := mover.global_position.z - mz
	check(absf(dm) > 0.5 and absf(dp - dm) < 0.3 and p.global_position.y > 4.0,
		"plataforma horizontal leva junto (plat %.2f, jogador %.2f)" % [dm, dp])
	var before: int = lvl._spawned.size()
	await place(Vector3(0, 0.1, -26))
	await frames(5)
	check(lvl._spawned.size() > before, "entrar na área dispara a chuva de caixas")


func test_enemies() -> void:
	print("inimigos")
	var e0 := lvl.get_node("Inimigos/Inimigo0") as Enemy3D
	var e1 := lvl.get_node("Inimigos/Inimigo1") as Enemy3D
	await place(Vector3(0, 0.1, 4))
	var start := e1.global_position
	var far := 0.0
	for i in 240:
		await physics_frame
		far = maxf(far, e1.global_position.distance_to(start))
	check((e1.state == Enemy3D.State.PATROL or e1.state == Enemy3D.State.JUMP) and far > 3.0, "patrulha sozinho (andou %.1f m)" % far + ("" if far > 3.0 else " estado %d em %s, próximo %s" % [e1.state, e1.global_position, e1.agent.get_next_path_position()]))
	await place(e1.global_position + Vector3(0, 0.1, -6) if e1.global_position.z > 26 else e1.global_position + Vector3(0, 0.1, 6))
	e1.model.rotation.y = atan2(-(p.global_position - e1.global_position).x, -(p.global_position - e1.global_position).z)
	await frames(5)
	check(e1.state == Enemy3D.State.CHASE, "vê o jogador e persegue")
	var hp := p.health.current
	var near := false
	for i in 240:
		await physics_frame
		near = near or e1.global_position.distance_to(p.global_position) < 2.0
		if p.health.current < hp:
			break
	check(near, "chega perto pelo NavigationAgent3D")
	check(p.health.current < hp, "ataque corpo a corpo tira vida do jogador")
	p.health.reset()
	# jogador bate no inimigo 0
	var hits := 0
	for i in 3:
		if not is_instance_valid(e0):
			break
		p.global_position = e0.global_position + Vector3(0, 0, 1.2)
		p.velocity = Vector3.ZERO
		p.model.rotation.y = 0.0
		await frames(2)
		var before := e0.health.current
		p.attack()
		await frames(4)
		if e0.health.current < before:
			hits += 1
		await seconds(0.5)
	check(hits == 3, "jogador acerta 3 golpes (%d)" % hits)
	await seconds(0.5)
	check(not is_instance_valid(e0), "inimigo morre com 3 golpes")
	p.health.reset()  # zera a invencibilidade (um inimigo pode ter acabado de bater)
	p.health.take_damage(99)
	await frames(2)
	check(p.global_position.distance_to(lvl.get_node("Spawn").global_position) < 0.5 and p.health.current == p.health.max_health,
		"jogador morto volta ao início com vida cheia (%.2f m, vida %d)" % [p.global_position.distance_to(lvl.get_node("Spawn").global_position), p.health.current])


func test_environment() -> void:
	print("ambiente")
	var dn := lvl.get_node("DayNight") as DayNight
	var sun := lvl.get_node("Sun") as DirectionalLight3D
	var moon := lvl.get_node("Moon") as DirectionalLight3D
	var env := (lvl.get_node("WorldEnvironment") as WorldEnvironment).environment
	check(env.fog_enabled and sun.shadow_enabled, "névoa e sombra do sol ligadas")
	dn.hour = 12.0
	dn.apply()
	check(sun.visible and sun.light_energy > dn.sun_energy * 0.9 and not dn.is_night, "meio-dia: sol forte")
	dn.hour = 0.0
	dn.apply()
	check(not sun.visible and moon.visible and dn.is_night, "meia-noite: só a lua")
	dn.enabled = false
	var h := dn.hour
	await seconds(0.5)
	check(dn.hour == h, "ciclo desligado: hora parada")
	dn.enabled = true
	await seconds(0.5)
	check(dn.hour > h, "ciclo ligado: hora anda")
	var torch := lvl.get_node("Tochas/Tocha") as Torch
	check(torch.fire.emitting and torch.light.visible, "tocha acesa com fogo")
	torch.set_lit(false)
	check(not torch.fire.emitting and not torch.light.visible, "tocha apaga")
	check((lvl.get_node("Dust") as CPUParticles3D).emitting, "poeira no ar")


func test_camera_feel() -> void:
	print("tremor e balanço da câmera")
	rig.set_first_person(false, true)
	await place(Vector3(0, 0.1, 4))
	rig.shake(1.0)
	var moved := 0.0
	for i in 10:
		await process_frame
		moved = maxf(moved, absf(rig.camera.h_offset) + absf(rig.camera.v_offset))
	check(moved > 0.02, "shake() mexe a câmera")
	await seconds(1.0)
	check(rig.get_trauma() == 0.0 and absf(rig.camera.h_offset) < 0.001, "tremor some sozinho")
	await place(Vector3(15, 0.1, 8))
	check(rig.get_trauma() > 0.3, "pisar no terremoto treme")
	await seconds(1.0)
	p.global_position = Vector3(0, 12, 4)
	p.velocity = Vector3.ZERO
	var shook := false
	for i in 120:
		await physics_frame
		shook = shook or rig.get_trauma() > 0.1
	check(shook, "queda alta treme ao pousar")
	rig.set_first_person(true, true)
	await place(Vector3(0, 0.1, 4))
	var lo := INF
	var hi := -INF
	Input.action_press("move_forward")
	for i in 60:
		await process_frame
		lo = minf(lo, rig.camera.v_offset)
		hi = maxf(hi, rig.camera.v_offset)
	Input.action_release("move_forward")
	check(hi - lo > 0.04, "1ª pessoa andando: cabeça balança (%.3f)" % (hi - lo))
	await tap("toggle_bob")
	check(not rig.head_bob, "B desliga o balanço")
	await place(Vector3(0, 0.1, 4))
	lo = INF
	hi = -INF
	Input.action_press("move_forward")
	for i in 60:
		await process_frame
		if i > 20:
			lo = minf(lo, rig.camera.v_offset)
			hi = maxf(hi, rig.camera.v_offset)
	Input.action_release("move_forward")
	check(hi - lo < 0.005, "sem balanço: câmera parada")
	rig.set_first_person(false, true)


# ---------------- navegação que se refaz, pulo, desvio, save, som ----------------

func path_length(from: Vector3, to: Vector3) -> float:
	var map := p.get_world_3d().navigation_map
	var path := NavigationServer3D.map_get_path(map, from, to, true)
	var total := 0.0
	for i in range(1, path.size()):
		total += path[i - 1].distance_to(path[i])
	return total if path.size() > 1 else INF


## Espera o NavRebaker terminar uma refeita nova (e o mapa atualizar).
func wait_rebake() -> bool:
	var rb := lvl.get_node("NavRebaker") as NavRebaker
	var before := rb.bakes
	for i in 400:
		await physics_frame
		if rb.bakes > before:
			await frames(3)
			return true
	return false


func test_navigation_changes() -> void:
	print("navegação que se refaz")
	await place(Vector3(0, 0.1, 4))
	var doors: Array[Door3D] = []
	for n in ["PortaPlaca", "PortaAlavanca", "PortaE"]:
		var d := lvl.get_node("Mecanismos/" + n) as Door3D
		doors.append(d)
		d.close()
	check(await wait_rebake(), "porta fechou: refez a navegação")
	var a := Vector3(28, 0, -6)
	var b := Vector3(32, 0, -6)
	var closed_len := path_length(a, b)
	doors[2].open()
	check(await wait_rebake(), "porta abriu: refez de novo")
	var open_len := path_length(a, b)
	check(closed_len > 10.0 and open_len < 6.0,
		"porta fechada desvia, aberta passa (%.1f m x %.1f m)" % [closed_len, open_len])
	# Caixa pesada parada no meio do caminho
	var box := lvl.get_node("Objetos/CaixaPesada") as RigidBody3D
	var from := Vector3(-2.5, 0, -3)
	var to := Vector3(2.5, 0, -3)
	var before := path_length(from, to)
	box.global_position = Vector3(0, 0.62, -3)
	box.linear_velocity = Vector3.ZERO
	box.sleeping = false
	check(await wait_rebake(), "caixa parou: refez a navegação")
	var after := path_length(from, to)
	check(before < 5.3 and after > before + 0.3, "caminho contorna a caixa (%.1f m -> %.1f m)" % [before, after])


func spawn_enemy(pos: Vector3, points: Array[Vector3]) -> Enemy3D:
	var e := (load("res://enemy/enemy.tscn") as PackedScene).instantiate() as Enemy3D
	var markers: Array[Node3D] = []
	for pt in points:
		var m := Marker3D.new()
		lvl.add_child(m)
		m.global_position = pt
		markers.append(m)
	e.patrol_points = markers
	e.patrol_wait = 30.0  # fica no ponto
	lvl.add_child(e)
	e.global_position = pos
	return e


func test_enemy_jump_and_avoid() -> void:
	print("inimigo pula e desvia")
	await place(Vector3(-20, 0.1, 10))  # longe da arena
	var e := spawn_enemy(Vector3(9, 0.1, 23.5), [Vector3(9, 1.0, 28)])
	var jumps := [0]
	e.jumped.connect(func() -> void: jumps[0] += 1)
	var top := 0.0
	for i in 400:
		await physics_frame
		top = maxf(top, e.global_position.y)
		if jumps[0] > 0 and e.is_on_floor() and e.global_position.y > 0.9:
			break
	check(jumps[0] > 0, "pula ao chegar no NavigationLink3D")
	check(e.global_position.y > 0.9 and e.is_on_floor(), "sobe no palco (y=%.2f)" % e.global_position.y)
	e.queue_free()
	# Dois inimigos de frente: com avoidance, passam um pelo outro.
	var l := spawn_enemy(Vector3(-4, 0.1, 37), [Vector3(5, 0, 37)])
	var r := spawn_enemy(Vector3(4, 0.1, 37), [Vector3(-5, 0, 37)])
	var closest := INF
	var passed := false
	for i in 400:
		await physics_frame
		closest = minf(closest, l.global_position.distance_to(r.global_position))
		if l.global_position.x > 2.5 and r.global_position.x < -2.5:
			passed = true
			break
	check(l.agent.avoidance_enabled, "avoidance ligado no agente")
	check(passed, "dois inimigos de frente passam um pelo outro")
	check(closest > 0.85, "não se trombam (menor distância %.2f m)" % closest)
	l.queue_free()
	r.queue_free()


func test_pause_and_save() -> void:
	print("pausa e save")
	var sg := root.get_node("SaveGame")
	sg.set("path", "user://teste_save_3d.json")  # não apaga o save de verdade
	sg.call("delete")
	await place(Vector3(0, 0.1, 4))
	await tap("pause")
	var menu := lvl.get_node("PauseMenu") as PauseMenu
	check(paused and menu.is_open(), "Esc pausa e abre o menu")
	await tap("pause")
	check(not paused and not menu.is_open(), "Esc de novo continua")
	# Salva um estado...
	var dn := lvl.get_node("DayNight") as DayNight
	var door := lvl.get_node("Mecanismos/PortaE") as Door3D
	var torch := lvl.get_node("Tochas").get_child(0) as Torch
	dn.hour = 15.0
	door.set_open(true, true)
	torch.set_lit(false)
	p.global_position = Vector3(3, 0.1, 2)
	p.health.set_current(2)
	await frames(2)
	lvl.save_game()
	check(sg.call("has_save"), "salvar cria o arquivo")
	# ...muda tudo...
	dn.hour = 3.0
	door.set_open(false, true)
	torch.set_lit(true)
	p.global_position = Vector3(-5, 0.1, 6)
	p.health.reset()
	await frames(2)
	# ...e carrega de volta (o menu faz isso abrindo a cena de novo).
	await lvl._apply_save(sg.call("read"))
	check(absf(dn.hour - 15.0) < 0.5, "save volta a hora (%.1f)" % dn.hour)
	check(door.is_open and not torch.lit, "save volta porta e tocha")
	check(p.global_position.distance_to(Vector3(3, 0.1, 2)) < 0.3 and p.health.current == 2,
		"save volta posição e vida do jogador")
	var mm := (load("res://menu/main_menu.tscn") as PackedScene).instantiate()
	root.add_child(mm)
	await frames(2)
	var cont: Button = null
	for b in mm.find_children("*", "Button", true, false):
		if (b as Button).text == "Continuar":
			cont = b
	check(cont != null and not cont.disabled, "menu inicial: Continuar liga com save")
	mm.queue_free()
	sg.call("delete")
	p.health.reset()


func test_sounds() -> void:
	print("som")
	for id in [&"jump", &"land", &"step", &"swing", &"hit", &"pick", &"door_open", &"door_close",
			&"lever", &"enemy_alert", &"enemy_jump", &"quake", &"pause", &"save"]:
		check(heard.has(id), "tocou " + id)

