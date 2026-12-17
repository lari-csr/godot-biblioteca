extends SceneTree
# Teste rápido em headless: godot --headless --path . -s res://tools/smoke_test.gd
# Simula entradas e confere cada mecânica da fase de teste.

const T := 32
var fails := 0
var lvl: Node2D
var p: Player
var heard: Array[StringName] = []  # sons tocados durante o teste


func check(cond: bool, msg: String) -> void:
	print(("OK   " if cond else "FAIL ") + msg)
	if not cond:
		fails += 1


func frames(n: int) -> void:
	for i in n:
		await physics_frame


func send(action: String, pressed: bool) -> void:
	var ev := InputEventAction.new()
	ev.action = action
	ev.pressed = pressed
	ev.strength = 1.0 if pressed else 0.0
	Input.parse_input_event(ev)
	Input.flush_buffered_events()


func press(action: String) -> void:
	send(action, true)


func release_all() -> void:
	for a: String in ["move_left", "move_right", "move_up", "move_down", "jump", "dash"]:
		if Input.is_action_pressed(a):
			send(a, false)


## Coloca o jogador numa célula (pés na superfície da linha "row") e espera assentar.
func place(col: int, row: int) -> void:
	release_all()
	p.respawn(Vector2(col * T + 16, row * T))
	await frames(10)


## Coluna inicial de uma área (mesma ordem/larguras do build_level.gd).
func area(i: int) -> int:
	var widths := [34, 30, 24, 30, 30, 26, 26, 34, 32, 22, 30, 26, 34, 31, 37, 14]
	var x := 0
	for k in i:
		x += widths[k]
	return x


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	root.get_node("Sfx").played.connect(func(id: StringName) -> void: heard.append(id))
	change_scene_to_file("res://level/test_level.tscn")
	await frames(20)
	lvl = current_scene
	p = lvl.get("player")
	check(p != null, "fase carregou com jogador")
	check(p.state == Player.State.IDLE, "começa parado (%s)" % Player.STATE_NAMES[p.state])

	# Aceleração / desaceleração
	press("move_right")
	await frames(3)
	check(p.state == Player.State.RUN, "correndo")
	check(p.velocity.x > 0.0 and p.velocity.x < p.max_speed, "acelera aos poucos (%.0f)" % p.velocity.x)
	await frames(20)
	check(is_equal_approx(p.velocity.x, p.max_speed), "chega à velocidade máxima")
	release_all()
	await frames(2)
	check(p.velocity.x > 0.0, "desacelera em vez de parar seco (%.0f)" % p.velocity.x)
	await frames(20)
	check(p.velocity.x == 0.0 and p.state == Player.State.IDLE, "parou")

	# Pulo cheio x pulo curto
	var y0 := p.global_position.y
	press("jump")
	await frames(2)
	check(p.state == Player.State.JUMP, "pulando")
	var top := y0
	for i in 40:
		await physics_frame
		top = minf(top, p.global_position.y)
	var full := y0 - top
	check(absf(full - p.jump_height) < 10.0, "pulo cheio ~%.0f px (%.0f)" % [p.jump_height, full])
	release_all()
	await frames(30)
	press("jump")
	await frames(3)
	release_all()
	top = y0
	for i in 40:
		await physics_frame
		top = minf(top, p.global_position.y)
	check(y0 - top < full * 0.6, "soltar cedo = pulo mais baixo (%.0f px)" % (y0 - top))

	# Queda mais pesada e velocidade máxima
	check(p.fall_gravity > p.jump_gravity, "gravidade maior na queda")
	p.respawn(Vector2(area(2) * T + 400, 2 * T))
	var max_v := 0.0
	for i in 40:
		await physics_frame
		max_v = maxf(max_v, p.velocity.y)
	check(max_v <= p.max_fall_speed + 0.1, "respeita queda máxima (%.0f)" % max_v)

	# Coyote time: sai da beirada e pula alguns frames depois
	var a := area(1)
	await place(a + 6, 20)
	press("move_right")
	for i in 30:
		await physics_frame
		if p.state == Player.State.FALL:
			break
	await frames(3)
	press("jump")
	await frames(2)
	check(p.state == Player.State.JUMP, "coyote time: pulou depois de sair da beirada")
	p.coyote_enabled = false
	p.double_jump_enabled = false
	await place(a + 6, 20)
	press("move_right")
	for i in 30:
		await physics_frame
		if p.state == Player.State.FALL:
			break
	await frames(3)
	press("jump")
	await frames(2)
	check(p.state != Player.State.JUMP, "sem coyote time não pula")
	p.coyote_enabled = true
	p.double_jump_enabled = true

	# Jump buffer: aperta pouco antes de pousar
	await place(a + 2, 20)
	p.respawn(Vector2((a + 2) * T + 16, 18 * T))
	for i in 30:
		await physics_frame
		if p.velocity.y > 0.0 and p.global_position.y > GROUND_Y() - 12.0:
			break
	press("jump")
	await frames(8)
	check(p.velocity.y < 0.0, "jump buffer: pulou ao pousar")

	# Pulo duplo
	await place(area(2) + 3, 20)
	press("jump")
	await frames(15)
	release_all()
	await frames(3)
	var vy := p.velocity.y
	press("jump")
	await frames(2)
	check(p.velocity.y < vy - 100.0, "pulo duplo no ar")

	# Parede: deslizar e pular
	a = area(3)
	p.respawn(Vector2((a + 11) * T + 16, 10 * T))
	release_all()
	press("move_left")
	await frames(30)
	check(p.state == Player.State.WALL, "na parede (%s)" % Player.STATE_NAMES[p.state])
	check(p.velocity.y <= p.wall_slide_speed + 0.1, "desliza devagar (%.0f)" % p.velocity.y)
	press("jump")
	await frames(2)
	check(p.velocity.x > 0.0 and p.velocity.y < 0.0, "pulo na parede empurra para longe")
	release_all()

	# Dash
	await place(area(4) + 3, 20)
	var x0 := p.global_position.x
	press("dash")
	await frames(2)
	check(p.state == Player.State.DASH, "dash")
	await frames(12)
	check(p.global_position.x - x0 > 100.0, "dash anda rápido (%.0f px)" % (p.global_position.x - x0))
	release_all()

	# Plataforma vazada: sobe por baixo e desce apertando para baixo
	a = area(5)
	await place(a + 7, 20)
	press("jump")
	await frames(40)
	release_all()
	await frames(10)
	check(absf(p.global_position.y - 17 * T) < 2.0 and p.is_on_floor(), "atravessou por baixo e ficou em cima")
	press("move_down")
	await frames(15)
	release_all()
	check(p.global_position.y > 17 * T + 10, "desceu apertando para baixo")

	# Escada
	a = area(6)
	await place(a + 10, 20)
	press("move_up")
	await frames(3)
	check(p.state == Player.State.CLIMB, "subiu na escada")
	await frames(150)
	release_all()
	await frames(10)
	check(absf(p.global_position.y - 10 * T) < 2.0 and p.is_on_floor(), "chegou ao topo da escada (y=%.0f)" % p.global_position.y)
	press("move_down")
	await frames(20)
	release_all()
	check(p.state == Player.State.CLIMB and p.global_position.y > 10 * T + 20, "desceu a escada a partir de cima")

	# Plataforma móvel leva junto
	var plat: Node2D = lvl.get_node("Platforms").get_child(0)
	p.respawn(plat.global_position + Vector2(48, -4))
	await frames(5)
	var px := p.global_position.x
	var moved := 0.0
	for i in 120:
		await physics_frame
		moved = maxf(moved, absf(p.global_position.x - px))
	check(p.is_on_floor() and not p.is_dead() and moved > 40.0, "plataforma móvel leva o jogador (%.0f px)" % moved)

	# Plataforma que cai e volta
	var fp: Node2D = lvl.get_node("Platforms").get_child(2)
	var fp_y := fp.global_position.y
	p.respawn(fp.global_position + Vector2(32, -2))
	await frames(60)
	check(fp.global_position.y > fp_y + 10.0, "plataforma caiu")
	await frames(200)
	check(is_equal_approx(fp.global_position.y, fp_y) and fp.visible, "plataforma voltou")

	# Mola
	await place(area(9) + 4, 20)
	p.respawn(Vector2((area(9) + 7) * T + 16, 18 * T))
	var min_y := INF
	for i in 50:
		await physics_frame
		min_y = minf(min_y, p.global_position.y)
	check(min_y < 10 * T, "mola jogou para cima (y=%.0f)" % min_y)

	# Espinho mata e volta ao checkpoint
	a = area(10)
	await place(a + 1, 20)
	var cp: Checkpoint = lvl.get_node("Checkpoints").get_child(9)
	check(cp.is_active, "checkpoint da área ativado")
	p.respawn(Vector2((a + 8) * T + 16, 19 * T))
	await frames(20)
	check(p.is_dead(), "espinho mata")
	await frames(50)
	check(not p.is_dead() and p.global_position.distance_to(cp.respawn_position) < 4.0, "voltou ao checkpoint")

	# Moedas
	var before: int = lvl.get("coins")
	var coin: Node2D = lvl.get_node("Coins").get_child(0)
	p.respawn(coin.global_position + Vector2(0, 10))
	await frames(5)
	check(lvl.get("coins") == before + 1, "moeda conta (%d/%d)" % [lvl.get("coins"), lvl.get("total_coins")])

	# Inimigo: vira na beirada e morre pisado
	var enemies := lvl.get_node("Enemies")
	var on_plat: Node2D = enemies.get_child(1)
	var turned := false
	var last_x := on_plat.global_position.x
	var last_dir := 0.0
	for i in 400:
		await physics_frame
		var d := signf(on_plat.global_position.x - last_x)
		if last_dir != 0.0 and d != 0.0 and d != last_dir:
			turned = true
		if d != 0.0:
			last_dir = d
		last_x = on_plat.global_position.x
	check(turned and on_plat.global_position.y < 18 * T, "inimigo vira na beirada sem cair")
	var en: Node2D = enemies.get_child(0)
	p.respawn(en.global_position + Vector2(0, -60))
	await frames(30)
	check(not is_instance_valid(en) or en.get("_dead"), "pular em cima derrota o inimigo")
	check(not p.is_dead(), "jogador sobrevive ao pisar")
	en = enemies.get_child(enemies.get_child_count() - 1)
	await place(int(en.global_position.x / T) - 3, 20)
	p.respawn(en.global_position + Vector2(0, -2))
	await frames(5)
	check(p.is_dead(), "encostar de lado mata")

	release_all()
	await test_shooter()
	await test_boss()
	await frames(40)
	for id: StringName in [&"jump", &"double_jump", &"wall_jump", &"dash", &"land", &"coin",
			&"checkpoint", &"spring", &"stomp", &"crumble", &"die", &"respawn"]:
		check(id in heard, "som tocou: " + id)
	print("\n%s (%d falhas)" % ["TUDO OK" if fails == 0 else "FALHOU", fails])
	quit(fails)


func GROUND_Y() -> float:
	return 20.0 * T


func shooters_in(a: int) -> Array[Node2D]:
	var list: Array[Node2D] = []
	for e: Node in lvl.get_node("Enemies").get_children():
		if e.has_signal("fired") and not e.has_signal("phase_changed") and e.global_position.x > a * T:
			list.append(e as Node2D)
	list.sort_custom(func(x: Node2D, y: Node2D) -> bool: return x.global_position.x < y.global_position.x)
	return list


func clear_projectiles() -> void:
	for pr in lvl.find_children("*", "Area2D", true, false):
		if pr.has_signal("hit"):
			pr.queue_free()


func test_shooter() -> void:
	print("-- inimigo que atira")
	var a := area(13)
	var list := shooters_in(a)
	check(list.size() == 3, "3 atiradores na área (%d)" % list.size())
	await place(a + 4, 20)
	await frames(150)
	check(not p.is_dead(), "atrás da parede não leva tiro")
	await place(a + 10, 20)
	var died := false
	for i in 150:
		await physics_frame
		if p.is_dead():
			died = true
			break
	check(died, "à vista, o tiro mata")
	await frames(40)
	list[2].set("target", null)  # só o do pilar atira agora
	var dirs: Array[Vector2] = []
	list[1].connect("fired", func(pr: Node2D) -> void: dirs.append(pr.get("direction")))
	await place(a + 24, 20)
	for i in 150:
		await physics_frame
		if not dirs.is_empty():
			break
	check(not dirs.is_empty() and dirs[0].y > 0.2, "atirador do pilar mira para baixo")
	await frames(45)
	clear_projectiles()
	var first := list[0]
	p.respawn(first.global_position + Vector2(0, -70))
	await frames(30)
	check(not is_instance_valid(first) or first.get("_dead"), "pular em cima derrota o atirador")
	check(not p.is_dead(), "jogador sobrevive ao pisar")


func test_boss() -> void:
	print("-- chefe")
	var a := area(14)
	var boss: Node2D = null
	for e: Node in lvl.get_node("Enemies").get_children():
		if e.has_signal("phase_changed"):
			boss = e
	check(boss != null, "chefe na fase")
	await place(a + 2, 20)
	await frames(30)
	check(boss.get("state") == 0, "longe: chefe dorme")
	await place(a + 18, 20)
	await frames(10)
	check(boss.call("is_active"), "perto: chefe acorda")
	var bar: Control = lvl.get("hud").get("_boss_box")
	check(bar.visible, "barra do chefe aparece")
	# leque e ondas (chamados direto)
	var count := [0]
	var counter := func(_pr: Node2D) -> void: count[0] += 1
	boss.connect("fired", counter)
	boss.set("phase", 2)
	boss.call("_shoot_fan")
	check(count[0] == 3, "fase 2: leque de 3 tiros")
	count[0] = 0
	boss.set("phase", 3)
	boss.call("_shoot_fan")
	boss.call("_land")
	check(count[0] == 7, "fase 3: 5 tiros + 2 ondas no chão (%d)" % count[0])
	boss.disconnect("fired", counter)
	boss.set("phase", 1)
	clear_projectiles()
	# encostar de lado mata e o chefe volta ao começo
	await place(a + 18, 20)
	p.respawn(boss.global_position + Vector2(-20, 0))
	await frames(5)
	check(p.is_dead(), "encostar de lado no chefe mata")
	boss.set("health", 3)
	await frames(60)
	check(boss.get("health") == boss.get("max_health") and boss.get("state") == 0, "jogador morreu: chefe reinicia")
	# 6 pisões, sem tiros para o teste não depender de sorte
	boss.set("projectile_scene", null)
	var phases: Array[int] = []
	boss.connect("phase_changed", func(ph: int) -> void: phases.append(ph))
	var hits := 0
	for i in 6:
		if not is_instance_valid(boss):
			break
		while is_instance_valid(boss) and boss.get("state") in [3, 4]:  # pulando ou piscando
			await physics_frame
		if not is_instance_valid(boss):
			break
		var before: int = boss.get("health")
		p.respawn(boss.global_position + Vector2(0, -110))
		for k in 40:
			await physics_frame
			if not is_instance_valid(boss) or boss.get("health") < before:
				break
		if not is_instance_valid(boss) or boss.get("health") < before:
			hits += 1
		p.respawn(Vector2((a + 3) * T, 20 * T))  # sai de perto
		await frames(2)
	check(hits == 6, "6 pisões na cabeça (%d)" % hits)
	check(2 in phases and 3 in phases, "passa pelas fases 2 e 3 %s" % [phases])
	await frames(70)
	check(not is_instance_valid(boss), "chefe derrotado some")
	check(not bar.visible, "barra do chefe some")
