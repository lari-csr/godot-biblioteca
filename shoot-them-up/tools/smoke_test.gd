extends SceneTree
# Teste rápido das mecânicas na fase de demonstração.
# godot --headless --path . -s res://tools/smoke_test.gd

var level: Node2D
var pf: Playfield
var ship: Ship
var eshots: ShotPool
var pshots: ShotPool
var director: StageDirector
var score: ScoreBoard
const TEST_SAVE := "user://shmup_record_test.cfg"
var oks := 0
var fails := 0


func check(cond: bool, msg: String) -> void:
	if cond:
		oks += 1
		print("  ok      ", msg)
	else:
		fails += 1
		print("  FALHOU  ", msg)


func frames(n: int) -> void:
	for i in n:
		await physics_frame


func load_level() -> void:
	if level:
		level.queue_free()
		await frames(2)
	Engine.time_scale = 1.0
	level = (load("res://level/demo_stage.tscn") as PackedScene).instantiate()
	# Recorde do teste num arquivo separado (não mexe no recorde de verdade).
	(level.get_node("Score") as ScoreBoard).save_path = TEST_SAVE
	root.add_child(level)
	pf = level.get_node("Playfield")
	ship = pf.get_node("Ship")
	eshots = pf.get_node("EnemyShots")
	pshots = pf.get_node("PlayerShots")
	director = level.get_node("Director")
	score = level.get_node("Score")
	await frames(2)


## Para a linha do tempo e limpa a tela, para testar uma coisa por vez.
func quiet() -> void:
	director.running = false
	for e in pf.get_node("Enemies").get_children():
		e.queue_free()
	eshots.clear()
	pshots.clear()
	ship.invincible_left = 0.0
	ship.bomb_left = 0.0
	await frames(2)


func _initialize() -> void:
	await test_playfield()
	await test_patterns()
	await test_pool()
	await test_ship()
	await test_items_and_weapons()
	await test_enemies_and_stage()
	await test_boss()
	await test_horizontal()
	DirAccess.remove_absolute(TEST_SAVE)
	print("\n%d ok, %d falharam" % [oks, fails])
	quit(1 if fails > 0 else 0)


func test_playfield() -> void:
	print("Playfield")
	await load_level()
	check(pf.size == pf.vertical_size and pf.rotation == 0.0, "vertical: tamanho e sem rotação")
	var sr := pf.screen_rect()
	check(is_equal_approx(sr.get_center().x, 320.0), "vertical: área centralizada na tela")


func test_patterns() -> void:
	print("Padrões")
	var fan: BulletPattern = load("res://patterns/fan.tres")
	var a := fan.angles(PI / 2.0)
	check(a.size() == 7 and is_equal_approx(a[3], PI / 2.0), "leque: 7 tiros centrados")
	check(is_equal_approx(a[6] - a[0], deg_to_rad(fan.spread_deg)), "leque: abertura certa")
	var circle: BulletPattern = load("res://patterns/circle.tres")
	check(circle.angles(0.0).size() == 16, "círculo: 16 tiros")
	var st: BulletPattern = load("res://patterns/straight_double.tres")
	check(is_equal_approx(st.side_offset(1) - st.side_offset(0), st.spacing), "reto: tiros lado a lado")
	await quiet()
	var em := PatternEmitter.new()
	pf.add_child(em)
	em.pool = eshots
	em.target = ship
	em.position = Vector2(100, 50)
	var spiral: BulletPattern = load("res://patterns/spiral.tres")
	em.fire_pattern(spiral, 0.0)
	em.fire_pattern(spiral, deg_to_rad(spiral.spin_deg))
	check(eshots.active_count() == 6, "espiral: 2 rajadas de 3")
	eshots.clear()
	# Mirado: o tiro sai na direção da nave.
	em.fire_pattern(load("res://patterns/aimed.tres"))
	var before := eshots.positions()[0]
	await frames(5)
	var after := eshots.positions()[0]
	var want := (ship.position - em.position).normalized()
	check((after - before).normalized().dot(want) > 0.99, "mirado: vai na direção da nave")
	eshots.clear()
	# Combinados: dois padrões no mesmo emissor.
	var two: Array[BulletPattern] = [load("res://patterns/circle.tres"), load("res://patterns/aimed_triple.tres")]
	em.patterns = two
	for p in two:
		em.fire_pattern(p)
	check(eshots.active_count() == 16 + 3, "combinados: círculo + mira juntos")
	eshots.clear()
	# Acelera e faz curva.
	var acc: BulletPattern = load("res://patterns/accel_circle.tres")
	em.fire_pattern(acc)
	await frames(30)
	var b0: Vector2 = eshots.positions()[0]
	await frames(10)
	var d1 := b0.distance_to(eshots.positions()[0])
	await frames(10)
	check(d1 > 0.0, "acelerando: tiro anda")
	eshots.clear()
	var curve: BulletPattern = load("res://patterns/curve_left.tres")
	em.fire_pattern(curve)
	var p0 := eshots.positions()[0]
	await frames(20)
	var p1 := eshots.positions()[0]
	await frames(20)
	var p2 := eshots.positions()[0]
	check(absf((p1 - p0).angle_to(p2 - p1)) > 0.05, "curva: muda de direção")
	eshots.clear()
	em.queue_free()


func test_pool() -> void:
	print("Pool de tiros")
	await quiet()
	ship.debug_invincible = true
	var nodes_before := level.get_tree().get_node_count()
	for i in 1500:
		eshots.fire(Vector2(randf() * pf.size.x, randf() * 200.0), randf() * TAU, 30.0, Color.RED)
	await frames(2)
	# Mede só a atualização (mover + colidir), chamando direto.
	var t0 := Time.get_ticks_usec()
	for i in 10:
		eshots._physics_process(1.0 / 60.0)
	var ms := (Time.get_ticks_usec() - t0) / 10000.0
	check(eshots.active_count() > 1000, "1500 tiros ativos (%d)" % eshots.active_count())
	check(level.get_tree().get_node_count() == nodes_before, "nenhum nó criado para os tiros")
	print("          atualizar 1500 tiros: %.2f ms por frame" % ms)
	eshots.clear()
	ship.debug_invincible = false


func test_ship() -> void:
	print("Nave")
	await quiet()
	Input.action_press("move_left")
	await frames(120)
	Input.action_release("move_left")
	check(is_equal_approx(ship.position.x, ship.edge), "não sai pela esquerda")
	var x0 := ship.position.x
	Input.action_press("move_right")
	Input.action_press("move_up")
	await frames(10)
	var fast := ship.position.x - x0
	Input.action_press("focus")
	x0 = ship.position.x
	await frames(10)
	var slow := ship.position.x - x0
	check(slow < fast * 0.6 and ship.focused, "foco: mais lenta (%.1f < %.1f)" % [slow, fast])
	Input.action_release("focus")
	Input.action_release("move_right")
	Input.action_release("move_up")
	await frames(2)
	check(ship.hit_radius < 4.0, "colisão pequena (%.1f px)" % ship.hit_radius)
	# Tiro contínuo.
	Input.action_press("shoot")
	await frames(30)
	check(pshots.active_count() >= 3, "tiro contínuo segurando o botão")
	Input.action_release("shoot")
	await frames(2)
	# Raspão.
	ship.position = Vector2(140, 300)
	var g0 := score.grazes
	eshots.fire(ship.position + Vector2(-60, -10), 0.0, 200.0, Color.RED)
	await frames(40)
	check(score.grazes == g0 + 1 and ship.alive, "raspão conta 1 e não mata")
	# Morte: vida, nível e multiplicador.
	ship.level = 3
	score.multiplier = 2.0
	var lives := ship.lives
	eshots.fire(ship.position + Vector2(0, -30), PI / 2.0, 200.0, Color.RED)
	await frames(20)
	check(not ship.alive and ship.lives == lives - 1, "acertado: perde uma vida")
	check(ship.level == 2, "nível do tiro cai ao morrer")
	check(score.multiplier == 1.0, "multiplicador volta para x1")
	await frames(int(ship.respawn_delay * 60) + 5)
	check(ship.alive and ship.is_invincible(), "renasce invencível")
	eshots.fire(ship.position + Vector2(0, -30), PI / 2.0, 200.0, Color.RED)
	await frames(20)
	check(ship.alive, "invencível não morre")
	# Bomba.
	ship.invincible_left = 0.0
	for i in 50:
		eshots.fire(Vector2(randf() * 200.0, 40), PI / 2.0, 10.0, Color.RED)
	var bombs := ship.bombs
	Input.action_press("bomb")
	await frames(2)
	Input.action_release("bomb")
	check(ship.bombs == bombs - 1 and eshots.active_count() == 0, "bomba apaga os tiros")
	await frames(int(ship.bomb_time * 60) + 2)


func test_items_and_weapons() -> void:
	print("Itens e armas")
	await quiet()
	ship.level = 1
	ship.collect(load("res://items/power.tres"))
	check(ship.level == 2 and ship.gun.level == 2, "power-up sobe o nível")
	# Nível 1, 2, 3 = 1 tiro, 3 tiros, leque.
	var counts := []
	for lv in [1, 2, 3]:
		pshots.clear()
		ship.level = lv
		ship.gun.level = lv
		ship.gun._fire_bullets()
		counts.append(pshots.active_count())
	check(counts == [1, 3, 5], "níveis: %s tiros" % str(counts))
	pshots.clear()
	# Item de arma alterna enquanto cai.
	var it := PowerItem.new()
	it.data = load("res://items/weapon.tres")
	it.collector = null
	it.bounds = pf.rect()
	it.position = Vector2(50, 50)
	pf.get_node("Items").add_child(it)
	var w0 := it.weapon
	await frames(int(it.data.cycle_time * 60) + 5)
	check(it.weapon != w0, "item de arma alterna (%s → %s)" % [w0.letter, it.weapon.letter])
	var shown := it.weapon
	it.collector = ship
	it.position = ship.position
	await frames(3)
	check(ship.weapon == shown, "pegou a arma %s" % ship.weapon.name)
	# Laser acerta o primeiro inimigo na frente.
	var e := spawn_enemy("res://enemies/stopper.tres", ship.position + Vector2(0, -80))
	await frames(2)
	ship.weapon = load("res://weapons/laser.tres")
	ship._sync_gun()
	var hp := e.hp
	Input.action_press("shoot")
	await frames(20)
	check(e.hp < hp and ship.gun.laser_length > 0.0, "laser tira vida (%d → %d)" % [hp, e.hp])
	Input.action_release("shoot")
	e.queue_free()
	# Míssil teleguiado faz a curva até o inimigo de lado.
	ship.weapon = load("res://weapons/missile.tres")
	ship._sync_gun()
	var side := spawn_enemy("res://enemies/stopper_spiral.tres", ship.position + Vector2(100, -120))
	await frames(2)
	hp = side.hp
	ship.gun._fire_bullets()
	await frames(90)
	check(not is_instance_valid(side) or side.hp < hp, "míssil acerta alvo fora da linha")
	if is_instance_valid(side):
		side.queue_free()
	# Ajudantes atiram junto.
	ship.weapon = load("res://weapons/spread.tres")
	ship._sync_gun()
	ship.collect(load("res://items/wingman.tres"))
	ship.collect(load("res://items/wingman.tres"))
	check(ship.wingmen.size() == 2, "dois ajudantes")
	pshots.clear()
	Input.action_press("shoot")
	await frames(20)
	Input.action_release("shoot")
	var xs := {}
	for p in pshots.positions():
		xs[roundi(p.x - ship.position.x)] = true
	check(xs.has(-22) or xs.has(22), "ajudantes atiram de lado")
	pshots.clear()


func spawn_enemy(data_path: String, pos: Vector2) -> EnemyShip:
	var e := (load("res://enemies/enemy_ship.tscn") as PackedScene).instantiate() as EnemyShip
	e.data = load(data_path)
	e.target = ship
	e.pool = eshots
	e.bounds = pf.rect()
	e.position = pos
	var dive := (load("res://stage/paths/dive.tscn") as PackedScene).instantiate() as Path2D
	dive.position = pos
	pf.get_node("Paths").add_child(dive)
	e.path = dive
	e._dist = 9999.0  # já chegou ao fim do caminho
	pf.get_node("Enemies").add_child(e)
	level.call("_on_enemy_spawned", e)  # liga pontos e itens como o diretor faria
	return e


func test_enemies_and_stage() -> void:
	print("Inimigos e roteiro")
	await load_level()
	ship.debug_invincible = true
	await frames(int(2.5 * 60))
	var enemies := pf.get_node("Enemies").get_children()
	check(enemies.size() >= 3, "formação entrou na hora (%d inimigos)" % enemies.size())
	check(pf.get_node("Paths").get_child_count() >= 1, "caminho Path2D criado")
	var e := enemies[0] as EnemyShip
	var p0 := e.position
	await frames(10)
	check(e.position.y > p0.y, "inimigo segue o caminho")
	# Torreta desce com o chão.
	var t := spawn_enemy("res://enemies/turret.tres", Vector2(100, 100))
	t._dist = 0.0
	var y0 := t.position.y
	await frames(60)
	check(is_equal_approx(t.position.y - y0, director.ground_speed), "torreta anda junto com o chão")
	# Solta item.
	var items := pf.get_node("Items")
	var n0 := items.get_child_count()
	var c := spawn_enemy("res://enemies/carrier.tres", Vector2(100, 120))
	await frames(2)
	var k0 := score.kills
	c.take_hit(999, c.position)
	await frames(2)
	check(items.get_child_count() == n0 + 1, "inimigo que solta item")
	check(score.kills == k0 + 1 and score.multiplier > 1.0, "pontos e multiplicador sobem")
	# Para e atira.
	var s := spawn_enemy("res://enemies/stopper.tres", Vector2(150, 80))
	s._dist = 0.0
	await frames(90)
	check(s.is_stopped() and eshots.active_count() > 0, "para e atira")
	ship.debug_invincible = false


func test_boss() -> void:
	print("Chefe")
	await load_level()
	ship.debug_invincible = true
	var lvl := level
	lvl.call("_unhandled_input", key_event("debug_boss"))
	await frames(int(2.6 * 60))
	var boss: BossShip = lvl.get("boss")
	check(boss != null, "F2 pula para o chefe")
	await frames(300)
	check(boss.state == BossShip.State.FIGHT and boss.phase_index == 0, "chefe entrou e lutando")
	check(eshots.active_count() > 0, "chefe atira")
	# Pisca ao levar tiro.
	boss.take_hit(1, boss.position)
	var amount: float = (boss.flash.target.material as ShaderMaterial).get_shader_parameter(&"amount")
	check(amount > 0.5, "chefe pisca ao ser atingido")
	# Parte destruída separadamente.
	var part := boss.parts[0]
	part.take_hit(999, part.position)
	check(part.broken and not part.emitter.active and boss.parts[1].can_be_hit(), "parte destruída sozinha")
	# Fase termina pela vida.
	boss.take_hit(boss.phase_hp, boss.position)
	check(boss.state == BossShip.State.PAUSE, "fase 1 acabou pela vida")
	await frames(int(boss.data.phase_pause * 60) + 5)
	check(boss.phase_index == 1, "começou a fase 2 (padrões diferentes)")
	# Tempo limite.
	boss.time_left = 0.05
	await frames(10)
	check(boss.phase_index == 1 and boss.state == BossShip.State.PAUSE, "tempo esgotado encerra a fase")
	await frames(int(boss.data.phase_pause * 60) + 5)
	check(boss.phase_index == 2, "fase 3")
	boss.take_hit(boss.phase_hp, boss.position)
	await frames(2)
	check(Engine.time_scale < 1.0, "câmera lenta ao derrotar")
	await frames(400)
	check(Engine.time_scale == 1.0, "tempo volta ao normal")
	var res: ResultScreen = lvl.get_node("UI/Result")
	check(res.visible, "tela de resultado")
	check(FileAccess.file_exists(score.save_path), "recorde salvo")
	ship.debug_invincible = false


func key_event(action: String) -> InputEventAction:
	var e := InputEventAction.new()
	e.action = action
	e.pressed = true
	return e


func test_horizontal() -> void:
	print("Rolagem horizontal")
	await load_level()
	await quiet()
	pf.direction = Playfield.Direction.HORIZONTAL
	await frames(2)
	check(is_equal_approx(pf.rotation, PI / 2.0) and pf.size == pf.horizontal_size, "gira 90° e muda o tamanho")
	var sr := pf.screen_rect()
	check(sr.size.is_equal_approx(Vector2(640, 360)), "ocupa a tela toda")
	var y0 := ship.position.y
	Input.action_press("move_right")
	await frames(10)
	Input.action_release("move_right")
	check(ship.position.y < y0, "direita na tela = para a frente no jogo")
	ship.position = Vector2(180, 500)
	await frames(1)
	var screen := ship.get_global_transform_with_canvas().origin
	check(screen.x < 320, "nave fica do lado esquerdo da tela")
	level.queue_free()
