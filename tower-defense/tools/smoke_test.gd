extends SceneTree
# Testa os sistemas sem abrir janela.
# godot --headless --path . -s res://tools/smoke_test.gd

var fails: int = 0


func ok(cond: bool, what: String) -> void:
	print(("ok    " if cond else "FALHA ") + what)
	if not cond:
		fails += 1


func enemy(id: String) -> EnemyData:
	return load("res://data/enemies/%s.tres" % id)


func tower(id: String) -> TowerData:
	return load("res://data/towers/%s.tres" % id)


func _initialize() -> void:
	await process_frame
	_enemies()
	_towers()
	await _targeting()
	_waves()
	_base_wallet()
	await _maze()
	await _builder_path_mode()
	print("\nTUDO OK (0 falhas)" if fails == 0 else "\n%d FALHA(S)" % fails)
	quit(1 if fails > 0 else 0)


func _make_enemy(id: String, route: PackedVector2Array, hp_mult: float = 1.0) -> Enemy:
	var e := Enemy.new()
	e.setup(enemy(id), hp_mult)
	root.add_child(e)
	e.set_route(route)
	return e


func _enemies() -> void:
	var b := enemy("blindado")
	ok(is_equal_approx(b.damage_mult(EnemyData.DamageType.PHYSICAL), 0.25), "blindado leva 25% de dano físico")
	ok(b.damage_mult(EnemyData.DamageType.EXPLOSIVE) == 1.0, "blindado leva dano normal de explosão")

	var route := PackedVector2Array([Vector2(0, 0), Vector2(100, 0), Vector2(100, 100)])
	var e := _make_enemy("comum", route, 2.0)
	ok(e.max_hp == 80.0, "multiplicador de vida da onda (40 × 2 = 80)")
	ok(is_equal_approx(e.remaining(), 200.0), "falta 200 px no começo")
	e._process(1.0)   # 55 px
	ok(is_equal_approx(e.remaining(), 145.0), "andou 55 px em 1 s")
	e.apply_slow(0.5, 2.0)
	ok(is_equal_approx(e.speed(), 27.5), "lentidão de 50% (55 → 27,5)")
	var real := e.take_damage(30.0, EnemyData.DamageType.PHYSICAL)
	ok(real == 30.0 and e.hp == 50.0, "dano comum entra inteiro")
	e.apply_burn(10.0, 1.0)
	e._process(0.5)
	ok(is_equal_approx(e.hp, 45.0), "queimadura: 10/s por 0,5 s = 5")
	var reached := [false]
	e.reached_end.connect(func(_x: Enemy) -> void: reached[0] = true)
	for i in 20:
		e._process(1.0)
	ok(reached[0], "chegou ao fim da rota")

	var boss := _make_enemy("chefe", route)
	boss.apply_slow(0.5, 1.0)
	ok(is_equal_approx(boss.speed(), 30.0 * (1.0 - 0.5 * 0.4)), "chefe resiste à lentidão (60%)")
	var died := [false]
	var a := _make_enemy("blindado", route)
	a.died.connect(func(_x: Enemy) -> void: died[0] = true)
	ok(is_equal_approx(a.take_damage(40.0, EnemyData.DamageType.PHYSICAL), 10.0), "blindado: 40 físico vira 10")
	a.take_damage(500.0, EnemyData.DamageType.EXPLOSIVE)
	ok(died[0] and not a.is_alive(), "morreu e avisou")
	ok(enemy("divisor").split_into == enemy("filhote") and enemy("divisor").split_count == 3, "divisor vira 3 filhotes")
	ok(enemy("voador").flying, "voador voa")
	boss.queue_free()


func _towers() -> void:
	var t := tower("rapida")
	ok(t.max_level() == 3, "rápida tem 3 níveis")
	ok(is_equal_approx(t.damage_at(2), 6.0 * 1.45), "nível 2: dano × 1,45")
	ok(t.upgrade_cost(1) == 50 and t.upgrade_cost(3) == -1, "custos de melhoria")
	ok(t.total_spent(3) == 60 + 50 + 90, "total gasto no nível 3")
	var tw := Tower.new()
	tw.data = t
	tw.level = 2
	ok(tw.sell_value(0.7) == roundi(110 * 0.7), "venda devolve 70% do gasto")
	tw.free()


func _targeting() -> void:
	var t := Tower.new()
	t.data = tower("rapida")
	t.position = Vector2(0, 0)
	root.add_child(t)
	var near := _make_enemy("comum", PackedVector2Array([Vector2(20, 0), Vector2(500, 0)]))
	var ahead := _make_enemy("blindado", PackedVector2Array([Vector2(100, 0), Vector2(500, 0)]))
	var far := _make_enemy("rapido", PackedVector2Array([Vector2(400, 0), Vector2(500, 0)]))
	var air := _make_enemy("voador", PackedVector2Array([Vector2(50, 50), Vector2(500, 0)]))
	air.position = Vector2(200, 200)   # fora do alcance
	await process_frame
	t.targeting = Tower.Targeting.FIRST
	ok(t._pick_target() == ahead, "alvo: primeiro (mais perto da base, no alcance)")
	t.targeting = Tower.Targeting.LAST
	ok(t._pick_target() == near, "alvo: último")
	t.targeting = Tower.Targeting.STRONGEST
	ok(t._pick_target() == ahead, "alvo: mais forte")
	t.targeting = Tower.Targeting.NEAREST
	ok(t._pick_target() == near, "alvo: mais perto")
	ok(t._pick_target() != far, "ignora fora do alcance")
	air.position = Vector2(10, 10)
	var c := Tower.new()
	c.data = tower("canhao")
	root.add_child(c)
	c.targeting = Tower.Targeting.NEAREST
	ok(c._pick_target() != air and t._pick_target() == air, "canhão ignora voador; rápida acerta")

	# suporte
	var s := Tower.new()
	s.data = tower("suporte")
	s.position = Vector2(60, 0)
	root.add_child(s)
	var lonely := Tower.new()
	lonely.data = tower("rapida")
	lonely.position = Vector2(600, 0)
	root.add_child(lonely)
	Tower.refresh_support(get_nodes_in_group(&"towers"))
	ok(is_equal_approx(t.buff_damage, 0.25) and is_equal_approx(t.damage(), 6.0 * 1.25), "suporte: +25% dano na vizinha")
	ok(lonely.buff_damage == 0.0, "suporte não alcança a distante")
	s.level = 2
	Tower.refresh_support(get_nodes_in_group(&"towers"))
	ok(is_equal_approx(t.buff_damage, 0.35), "suporte nível 2: +35%")

	# projétil com área
	var p := Projectile.new()
	p.target = ahead
	p.damage = 20.0
	p.damage_type = EnemyData.DamageType.EXPLOSIVE
	p.splash_radius = 200.0
	p.hits_air = false
	p.tower = c
	root.add_child(p)
	p.global_position = ahead.position
	var hp_near := near.hp
	var hp_air := air.hp
	p._process(0.016)
	ok(near.hp == hp_near - 20.0 and air.hp == hp_air, "área acerta os de chão, não o voador")
	ok(c.total_damage >= 40.0, "torre soma o dano do projétil")
	for n in [t, c, s, lonely, near, ahead, far, air]:
		n.queue_free()
	await process_frame


func _waves() -> void:
	var w := WaveData.new()
	var g1 := WaveGroup.new()
	g1.enemy = enemy("comum")
	g1.count = 3
	g1.interval = 1.0
	var g2 := WaveGroup.new()
	g2.enemy = enemy("comum")
	g2.count = 2
	g2.interval = 0.5
	g2.delay = 2.0
	g2.path = 1
	w.groups.assign([g1, g2])
	ok(w.duration() == 2.5, "duração da onda")
	ok(w.summary() == [[enemy("comum"), 5]], "prévia soma o mesmo inimigo")
	var sp := WaveSpawner.new()
	sp.waves.assign([w, w])
	sp.time_between = 10.0
	sp.early_bonus_per_second = 2.0
	root.add_child(sp)
	var count := [0, 0]
	sp.spawn_requested.connect(func(_d: EnemyData, path: int, _h: float) -> void: count[path] += 1)
	ok(sp.can_call() and sp.early_bonus() == 0, "1ª onda espera o jogador, sem bônus")
	sp.call_next()
	for i in 30:
		sp._process(0.1)
	ok(count == [3, 2], "soltou 3 no caminho 0 e 2 no caminho 1")
	ok(not sp.is_spawning() and sp.countdown > 0.0, "contagem para a próxima começou")
	sp._process(4.0)
	var bonus := sp.early_bonus()
	ok(bonus == int(sp.countdown * 2.0) and bonus > 0, "bônus por chamar cedo (%d)" % bonus)
	ok(sp.call_next() == bonus and sp.current == 1, "chamou a 2ª onda com bônus")
	sp.skip()
	ok(sp.finished(), "pular a última onda termina tudo")
	sp.queue_free()


func _base_wallet() -> void:
	var b := Base.new()
	b.max_lives = 20
	root.add_child(b)
	ok(b.stars() == 3, "20/20 vidas: 3 estrelas")
	b.take(5)
	ok(b.stars() == 2, "15/20: 2 estrelas")
	b.take(8)
	ok(b.stars() == 1, "7/20: 1 estrela")
	var gone := [false]
	b.destroyed.connect(func() -> void: gone[0] = true)
	b.take(99)
	ok(b.lives == 0 and gone[0] and b.stars() == 0, "base destruída")
	b.queue_free()
	var w := Wallet.new()
	w.money = 50
	ok(not w.pay(60) and w.money == 50, "não paga sem dinheiro")
	ok(w.pay(30) and w.money == 20, "paga")


func _maze() -> void:
	var lm: LevelMap = load("res://game/level_2.tscn").instantiate()
	root.add_child(lm)
	var grid := BuildGrid.new()
	grid.ground = lm.ground
	root.add_child(grid)
	var router := MazeRouter.new()
	router.grid = grid
	root.add_child(router)
	await process_frame
	var start := grid.cell_at(lm.spawns()[0].position)
	var goal := grid.cell_at(lm.base.position)
	ok(grid.bounds() == Rect2i(0, 0, 22, 13), "mapa 22×13")
	ok(not grid.tile_buildable(Vector2i(7, 0)) and not grid.tile_walkable(Vector2i(7, 0)), "pedra: não constrói, não anda")
	ok(grid.tile_buildable(Vector2i(5, 5)) and grid.tile_walkable(Vector2i(5, 5)), "grama: constrói e anda")
	var r := router.route(start, goal)
	ok(r.size() > 20 and r[r.size() - 1] == grid.center(goal), "acha rota até a base (%d passos)" % r.size())
	# parede na coluna 5 inteira menos uma célula: a última fecharia
	var col := 5
	var hole := Vector2i(col, 11)
	for y in 13:
		if y != hole.y:
			grid.occupy(Vector2i(col, y), Node.new())
	ok(router.has_route(start, goal), "com um buraco ainda passa")
	var starts: Array[Vector2i] = [start, grid.cell_at(lm.spawns()[1].position)]
	ok(router.would_block(hole, starts, goal), "fechar o buraco bloqueia: proibido")
	ok(not router.would_block(Vector2i(9, 3), starts, goal), "outra célula não bloqueia")
	var longer := router.route(start, goal)
	ok(longer.size() > r.size(), "a parede alonga a rota")
	for n in [lm, grid, router]:
		n.queue_free()
	await process_frame


func _builder_path_mode() -> void:
	var lm: LevelMap = load("res://game/level_1.tscn").instantiate()
	root.add_child(lm)
	var grid := BuildGrid.new()
	grid.ground = lm.ground
	root.add_child(grid)
	var w := Wallet.new()
	w.money = 100
	root.add_child(w)
	var b := Builder.new()
	b.grid = grid
	b.wallet = w
	b.towers_parent = lm
	b.projectile_parent = lm
	lm.add_child(b)
	await process_frame
	var pts := lm.path_points(0)
	var on_path := grid.cell_at(pts[pts.size() / 2])
	ok(not grid.tile_buildable(on_path), "caminho pintado não deixa construir")
	var rapida := tower("rapida")
	ok(b.reason(on_path, rapida) == "Não dá para construir aqui", "motivo: caminho")
	ok(b.reason(Vector2i(2, 5), rapida) != "", "pedra bloqueia")
	b.placing = rapida
	var t := b.try_place(Vector2i(3, 3))
	ok(t != null and w.money == 40, "construiu e pagou 60")
	ok(b.reason(Vector2i(3, 3), rapida) == "Já tem uma torre", "célula ocupada")
	ok(b.reason(Vector2i(4, 3), rapida) == "Dinheiro insuficiente", "sem dinheiro")
	b.select(t)
	w.money = 100
	ok(b.upgrade_selected() and t.level == 2 and w.money == 50, "melhorou para o nível 2")
	var refund := b.sell_selected()
	ok(refund == roundi(110 * 0.7) and w.money == 50 + refund and grid.is_free(Vector2i(3, 3)), "vendeu e liberou a célula")
	ok(lm.path_points(0)[-1] == lm.base.position, "caminho termina na base")
	lm.queue_free()
	for n in [grid, w]:
		n.queue_free()
	await process_frame
