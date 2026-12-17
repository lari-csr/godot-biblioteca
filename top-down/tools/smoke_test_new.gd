extends SceneTree
# Teste rápido das mecânicas novas: combate, status, furtividade, chefe, aliado e masmorra.
# godot --headless --path . -s res://tools/smoke_test_new.gd

var level: Node2D
var player: Player
var hud: Hud
var oks: int = 0
var fails: int = 0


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


func act(action: String, pressed: bool) -> void:
	var e := InputEventAction.new()
	e.action = action
	e.pressed = pressed
	Input.parse_input_event(e)


func tap(action: String) -> void:
	act(action, true)
	await frames(2)
	act(action, false)
	await frames(2)


func tile(x: float, y: float) -> Vector2:
	return Vector2(x * 16 + 8, y * 16 + 8)


func teleport(x: float, y: float, face: Vector2 = Vector2.RIGHT) -> void:
	player.global_position = tile(x, y)
	player.velocity = Vector2.ZERO
	player.facing = face
	await frames(3)
	while level.get("_changing"):
		await physics_frame
	player.global_position = tile(x, y)
	player.respawn_point = tile(x, y)
	player.facing = face
	await frames(3)


func spawn(path: String, at: Vector2, props: Dictionary = {}) -> Node2D:
	var n := (load(path) as PackedScene).instantiate() as Node2D
	n.position = at
	for k: String in props:
		n.set(k, props[k])
	level.get_node("World").add_child(n)
	return n


func fresh() -> void:
	player.stamina.refill()
	player.status.clear()
	player.health.reset()
	player.skills.reset_cooldowns()
	player.set("_iframes", 0.0)


func _initialize() -> void:
	level = (load("res://level/test_level.tscn") as PackedScene).instantiate()
	root.add_child(level)
	player = level.get_node("World/Player")
	hud = level.get_node("HUD")
	await frames(5)
	await combat()
	await status_tests()
	await stealth()
	await boss_and_ally()
	level.queue_free()
	await frames(3)
	await dungeon()
	print("\n%d ok, %d falhas" % [oks, fails])
	quit(1 if fails > 0 else 0)


func combat() -> void:
	print("Combo")
	await teleport(84, 58)
	fresh()
	var steps: Array[int] = []
	var dmg: Array[int] = []
	player.combo_hit.connect(func(s: int) -> void:
		steps.append(s)
		dmg.append(player.get_node("Sword").damage))
	for i in 3:
		await tap("attack")
		await frames(8)
	await frames(30)
	check(steps == ([0, 1, 2] as Array[int]), "3 golpes encadeados (%s)" % str(steps))
	check(dmg.size() == 3 and dmg[2] > dmg[0], "último golpe mais forte (%s)" % str(dmg))
	check(player.stamina.current < player.stamina.max_stamina, "ataque gasta stamina")
	await frames(150)
	check(is_equal_approx(player.stamina.current, player.stamina.max_stamina), "stamina volta parada")

	print("Bloqueio e parry")
	fresh()
	var blocked := [0]
	var parried := [0]
	player.blocked.connect(func() -> void: blocked[0] += 1)
	player.parried.connect(func(_a: Node2D) -> void: parried[0] += 1)
	act("block", true)
	await frames(20)
	var p := spawn("res://projectile/projectile.tscn", player.global_position + Vector2(30, -7), {"direction": Vector2.LEFT})
	await frames(30)
	check(player.state == Player.State.BLOCK, "segurando Q = bloqueando")
	check(blocked[0] == 1 and player.health.current == player.health.max_health, "bloqueio segura o golpe")
	check(player.stamina.current < player.stamina.max_stamina, "bloqueio gasta stamina")
	act("block", false)
	await frames(30)
	fresh()
	p = spawn("res://projectile/projectile.tscn", player.global_position + Vector2(30, -7), {"direction": Vector2.LEFT})
	await frames(6)
	act("block", true)
	await frames(15)
	act("block", false)
	check(parried[0] == 1 and not is_instance_valid(p), "parry no instante certo desfaz o tiro")
	var dummy := spawn("res://enemy/enemy.tscn", player.global_position + Vector2(60, 0), {"can_see": false}) as Enemy
	await frames(2)
	dummy.stun(1.0)
	await frames(2)
	check(dummy.state == Enemy.State.STUN, "inimigo atordoado pelo parry")
	dummy.queue_free()

	print("Habilidades")
	fresh()
	await frames(20)
	var fails_seen: Array[String] = []
	player.action_failed.connect(func(w: String) -> void: fails_seen.append(w))
	await tap("skill_1")
	check(player.state == Player.State.SKILL and player.skills.remaining(0) > 0.0, "giro usa e entra em recarga")
	await frames(40)
	await tap("skill_1")
	check(fails_seen.has("Recarregando"), "giro em recarga não sai")
	await tap("skill_2")
	check(player.velocity.length() > player.max_speed * 2.0, "investida avança rápido")
	await frames(30)
	var fire := [null]
	level.get_node("World").child_entered_tree.connect(func(n: Node) -> void:
		if n.name.begins_with("Fireball"): fire[0] = n)
	await tap("skill_3")
	check(fire[0] != null, "bola de fogo sai")
	await frames(20)
	player.stamina.drain(999.0)
	player.skills.reset_cooldowns()
	await tap("skill_1")
	check(fails_seen.has("Sem stamina"), "sem stamina não usa habilidade")
	fresh()
	await frames(30)


func status_tests() -> void:
	print("Status")
	await teleport(124, 58)
	fresh()
	var poison := load("res://status_effects/effects/poison.tres") as StatusEffectData
	player.apply_status(poison)
	check(player.status.has(&"poison"), "veneno aplicado")
	await frames(130)
	check(player.health.current == player.health.max_health - 1, "veneno tira vida com o tempo")
	fresh()
	player.apply_status(load("res://status_effects/effects/slow.tres"))
	check(player.status.speed_mult() < 1.0, "lentidão reduz velocidade")
	fresh()
	player.apply_status(load("res://status_effects/effects/freeze.tres"))
	act("move_right", true)
	await frames(20)
	check(player.velocity.length() < 1.0, "congelado não anda")
	act("move_right", false)
	fresh()
	# Poça de queimadura na sala 9.
	await teleport(136, 52)
	await frames(20)
	check(player.status.has(&"burn"), "poça aplica queimadura")
	await teleport(124, 58)
	fresh()
	var e := spawn("res://enemy/enemy.tscn", tile(130, 62), {"can_see": false}) as Enemy
	await frames(2)
	e.apply_status(load("res://status_effects/effects/burn.tres"))
	var hp := e.health.current
	await frames(70)
	check(e.health.current < hp, "inimigo também queima")
	e.queue_free()

	print("Inimigo que foge")
	var c := spawn("res://enemy/coward.tscn", tile(128, 58)) as Enemy
	await frames(5)
	var d0 := c.global_position.distance_to(player.global_position)
	c.health.damage(c.health.current - 1)
	await frames(60)
	check(c.state == Enemy.State.FLEE and c.global_position.distance_to(player.global_position) > d0, "foge com pouca vida")
	c.queue_free()
	fresh()


func stealth() -> void:
	print("Furtividade")
	await teleport(127, 37)
	fresh()
	# Guarda parado olhando para a direita, longe dos outros.
	var g := spawn("res://enemy/guard.tscn", tile(124, 37), {"territory": Rect2()}) as Enemy
	await frames(2)
	var aw := g.awareness
	aw.darkness = 0.0
	g.facing = Vector2.RIGHT
	await frames(60)
	check(aw.suspicion > 0.0, "vendo o jogador, a suspeita sobe")
	await frames(60)
	check(aw.state == Awareness.State.ALERT and g.state == Enemy.State.CHASE, "suspeita cheia = alerta e persegue")
	g.queue_free()
	await frames(2)

	g = spawn("res://enemy/guard.tscn", tile(124, 37)) as Enemy
	await frames(2)
	aw = g.awareness
	aw.darkness = 0.0
	g.facing = Vector2.LEFT
	await teleport(140, 37)
	NoiseEvent.make(level.get_node("World"), tile(121, 37), 80.0, 0.4)
	await frames(5)
	check(aw.state == Awareness.State.SUSPICIOUS, "barulho deixa desconfiado")
	await frames(30)
	check(g.state == Enemy.State.INVESTIGATE, "desconfiado vai investigar")
	aw.calm_down()
	await frames(2)
	aw.darkness = 1.0
	var dark_range: float = aw.call("_range_base")
	aw.darkness = 0.0
	check(dark_range < aw.sight_range, "no escuro enxerga menos (%.0f < %.0f)" % [dark_range, aw.sight_range])
	act("crouch", true)
	await frames(5)
	check(player.is_crouching(), "Ctrl/V agacha")
	act("crouch", false)

	# Ataque pelas costas.
	g.queue_free()
	g = spawn("res://enemy/guard.tscn", tile(132, 37), {"can_see": false}) as Enemy
	await frames(3)
	g.facing = Vector2.RIGHT
	g.awareness.facing = Vector2.RIGHT
	await teleport(130.6, 37.2, Vector2.RIGHT)
	var stabbed := [false]
	g.backstabbed.connect(func() -> void: stabbed[0] = true)
	await tap("attack")
	await frames(10)
	check(stabbed[0] and not is_instance_valid(g), "ataque pelas costas derrota na hora")
	await frames(40)

	# Armário: escondido o guarda não vê.
	var closet: HidingSpot = null
	for n in level.get_node("World").get_children():
		if n is HidingSpot and (n as HidingSpot).kind == HidingSpot.Kind.CLOSET:
			closet = n
			break
	player.toggle_hide(closet)
	check(player.state == Player.State.HIDDEN and player.is_hidden(), "entra no armário")
	player.toggle_hide(closet)
	check(player.state == Player.State.IDLE, "sai do armário")
	# Jogar pedra
	var stones := [0]
	level.get_node("World").child_entered_tree.connect(func(n: Node) -> void:
		if n is ThrownStone: stones[0] += 1)
	await tap("throw")
	check(stones[0] == 1, "T joga pedra")
	await frames(60)


func boss_and_ally() -> void:
	print("Aliado")
	fresh()
	var ally: Ally = null
	var boss: Boss = null
	for n in level.get_node("World").get_children():
		if n is Ally:
			ally = n
		if n is Boss:
			boss = n
	player.can_take_damage = false
	await teleport(140, 21)
	player.global_position = ally.global_position + Vector2(-20, 0)
	await frames(10)
	check(ally.is_recruited(), "aliado é recrutado ao chegar perto")
	var dummy := spawn("res://enemy/enemy.tscn", ally.global_position + Vector2(30, -10), {"can_see": false, "patrol_speed": 0.0}) as Enemy
	var hp := dummy.health.current
	await frames(120)
	check(not is_instance_valid(dummy) or dummy.health.current < hp, "aliado ataca o inimigo mais perto")
	# Longe, do outro lado da parede: acha o caminho andando (sem teletransporte).
	ally.global_position = tile(121, 1.5)
	ally.velocity = Vector2.ZERO
	var jump := 0.0
	var last := ally.global_position
	var took := 0
	for i in 900:
		await physics_frame
		jump = maxf(jump, ally.global_position.distance_to(last))
		last = ally.global_position
		took = i
		if ally.global_position.distance_to(player.global_position) < 50:
			break
	check(ally.global_position.distance_to(player.global_position) < 50, "aliado acha o caminho até o jogador (%d frames)" % took)
	check(jump < 8.0, "aliado anda, não teletransporta (maior passo %.1f)" % jump)

	print("Chefe")
	var states: Array[int] = []
	player.global_position = boss.global_position + Vector2(0, 70)
	await frames(30)
	check(boss.state != Boss.State.SLEEP, "chefe acorda com o jogador perto")
	check(hud.get("_boss_bar").visible, "barra de vida do chefe aparece")
	for i in 240:
		await physics_frame
		if states.is_empty() or states[-1] != boss.state:
			states.append(boss.state)
	var told := states.find(Boss.State.TELEGRAPH)
	check(told >= 0 and states.find(Boss.State.ATTACK, told) > told, "avisa antes do golpe")
	boss.health.damage(int(boss.health.max_health * 0.4))
	await frames(5)
	check(boss.phase == 1, "muda de fase com menos vida")
	boss.health.damage(boss.health.current)
	await frames(10)
	check(not hud.get("_boss_bar").visible, "barra some quando o chefe morre")
	player.can_take_damage = true


func dungeon() -> void:
	print("Gerador da masmorra")
	var ok_path := true
	var ok_key := true
	var ok_locked := true
	for s in range(1, 201):
		var gen := DungeonGenerator.new(s, 8)
		for cell: Vector2i in gen.rooms:
			ok_path = ok_path and not gen.path_to(cell).is_empty()
		var key_cell := Vector2i.ZERO
		for cell: Vector2i in gen.rooms:
			if gen.room(cell).kind == DungeonGenerator.Kind.KEY:
				key_cell = cell
		ok_key = ok_key and gen.reachable_without_key(key_cell)
		ok_locked = ok_locked and not gen.reachable_without_key(gen.boss)
	check(ok_path, "200 sementes: caminho do início a todas as salas")
	check(ok_key, "chave sempre antes da porta trancada")
	check(ok_locked, "chefe sempre atrás da porta trancada")
	var a := DungeonGenerator.new(42)
	var b := DungeonGenerator.new(42)
	check(a.rooms.keys() == b.rooms.keys() and a.boss == b.boss, "mesma semente = mesma masmorra")

	print("Masmorra")
	var scene := (load("res://dungeon/dungeon.tscn") as PackedScene).instantiate()
	scene.set("seed_value", 1234)
	root.add_child(scene)
	level = scene
	player = scene.get_node("World/Player")
	hud = scene.get_node("HUD")
	await frames(5)
	var gen: DungeonGenerator = scene.get("gen")
	check(scene.get_node("Rooms").get_child_count() == 8, "8 salas montadas")
	check((scene.get("visited") as Dictionary).size() == 1, "minimapa: só a sala inicial visitada")
	# Entra numa sala de inimigos vizinha do início.
	var target_cell := Vector2i(999, 999)
	for n in gen.room(gen.start).links:
		if gen.room(n).kind == DungeonGenerator.Kind.ENEMIES or gen.room(n).kind == DungeonGenerator.Kind.KEY:
			target_cell = n
	if target_cell == Vector2i(999, 999):
		target_cell = gen.room(gen.start).links[0]
	var center := Vector2(target_cell.x * 640 + 320, target_cell.y * 368 + 184)
	player.can_take_damage = false
	player.global_position = center
	await frames(60)
	var doors: Array = (scene.get("_doors") as Dictionary)[target_cell]
	var alive: int = (scene.get("_alive") as Dictionary)[target_cell]
	var closed := true
	for d: Node in doors:
		closed = closed and not d.get("is_open")
	check(alive > 0 and closed, "portas fecham ao entrar (%d inimigos)" % alive)
	check((scene.get("visited") as Dictionary).has(target_cell), "minimapa revela a sala visitada")
	for e in scene.get_tree().get_nodes_in_group("enemies"):
		var r := Rect2(Vector2(target_cell.x * 640, target_cell.y * 368), Vector2(640, 368))
		if r.has_point((e as Node2D).global_position):
			(e as Enemy).health.damage(99)
	await frames(10)
	var opened := true
	for d: Node in doors:
		opened = opened and (d.get("is_open") or d.get("needs_key"))
	check(opened, "portas abrem ao derrotar todos")
	var old_seed: int = scene.get("seed_value")
	act("new_dungeon", true)
	await frames(3)
	act("new_dungeon", false)
	await frames(10)
	check(scene.get("seed_value") != old_seed and scene.get_node("Rooms").get_child_count() == 8, "F2 gera outra masmorra (semente %d)" % scene.get("seed_value"))
	check((scene.get("visited") as Dictionary).size() == 1, "minimapa recomeça")
