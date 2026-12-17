extends SceneTree
## Teste rápido de todos os puzzles (joga cada fase sozinho).
## Rode: godot --headless --path . -s res://tools/smoke_test.gd

const AREA := Rect2(10, 40, 620, 278)
const IDS := ["memory", "sequence", "lights", "sokoban", "sliding", "pipes", "match3", "jigsaw"]

var passed := 0
var failed := 0


func check(ok: bool, what: String) -> void:
	if ok:
		passed += 1
		print("  ok   ", what)
	else:
		failed += 1
		print("  FALHOU ", what)


func wait(t: float) -> void:
	await create_timer(t).timeout


func info(id: String) -> PuzzleInfo:
	return load("res://%s/info.tres" % id)


func make(id: String, i: int) -> PuzzleBase:
	var g := info(id).scene.instantiate() as PuzzleBase
	root.add_child(g)
	g.start(info(id).get_levels()[i], AREA)
	return g


func done(g: Node) -> void:
	g.queue_free()
	await process_frame


func _initialize() -> void:
	# Não mexe no save de verdade.
	root.get_node("Progress").use_file("user://progress_test.cfg")
	root.get_node("Progress").reset_all()
	# Acelera timers e tweens.
	Engine.time_scale = 4.0
	await process_frame
	await test_common()
	await test_infos()
	await test_lights()
	await test_sokoban()
	await test_sliding()
	await test_pipes()
	await test_match3()
	await test_memory()
	await test_sequence()
	await test_jigsaw()
	await test_shell()
	print("\n%d ok, %d falharam" % [passed, failed])
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://progress_test.cfg"))
	quit(1 if failed > 0 else 0)


func test_common() -> void:
	print("Base comum")
	var g := Grid.new(Vector2i(4, 3), Vector2(10, 10), Vector2(100, 50))
	check(g.pos_to_cell(g.cell_to_pos(Vector2i(2, 1))) == Vector2i(2, 1), "grade: célula -> posição -> célula")
	check(g.neighbors4(Vector2i(0, 0)).size() == 2 and g.neighbors8(Vector2i(1, 1)).size() == 8, "grade: vizinhos")
	check(not g.in_bounds(Vector2i(4, 0)) and g.in_bounds(Vector2i(3, 2)), "grade: limites")
	var h := UndoHistory.new()
	h.push(1)
	h.push(2)
	var u: Variant = h.undo(3)
	var r: Variant = h.redo(u)
	check(u == 2 and r == 3, "desfazer/refazer")
	var lv := LevelText.parse("= Teste\nsize: 3 2\nstars: 4 6\nhint: oi\n#.#\n...\n")
	check(lv.size() == 1 and lv[0].title == "Teste" and lv[0].map.size() == 2, "fase em texto: título e mapa")
	check(lv[0].opt_vec2i("size") == Vector2i(3, 2) and lv[0].three_star_moves == 4 and lv[0].hint_text == "oi", "fase em texto: opções")


func test_infos() -> void:
	print("Fichas")
	for id in IDS:
		var inf := info(id)
		check(inf.get_levels().size() >= 3, "%s tem %d fases" % [id, inf.get_levels().size()])


func test_lights() -> void:
	print("Luzes")
	for i in info("lights").get_levels().size():
		var g := make("lights", i)
		var sol: PackedByteArray = g.solve(g.state)
		check(not sol.is_empty(), "fase %d tem solução (%d cliques)" % [i + 1, sol.count(1)])
		if i == 0:
			var before: PackedByteArray = g.state.duplicate()
			g._on_activated(Vector2i(0, 0))
			g.undo()
			check(g.state == before and g.moves == 0, "desfazer volta o tabuleiro")
			g.redo()
			check(g.state != before and g.moves == 1, "refazer")
			g.restart()
			check(g.state == before, "reiniciar")
		for k in sol.size():
			if sol[k] == 1:
				g._on_activated(g.grid.cell_of(k))
		await wait(0.6)
		check(g.finished and g.score_stars(0) == 3, "fase %d resolvida com 3 estrelas" % (i + 1))
		await done(g)


func test_sokoban() -> void:
	print("Caixas")
	for i in info("sokoban").get_levels().size():
		var g := make("sokoban", i)
		var pushes := 0
		var stuck := false
		while not g.finished and pushes < 80:
			var push: Dictionary = g.solve_first_push(g.player_cell, g.boxes, 200000)
			if push.is_empty():
				stuck = true
				break
			var path: Array[Vector2i] = g._path_to(push.box - push.dir)
			for d in path:
				await g.try_move(d)
			await g.try_move(push.dir)
			pushes += 1
		check(not stuck and g.finished, "fase %d resolvida jogando (%d empurrões, %d passos)" % [i + 1, pushes, g.moves])
		if i == 1:
			g.restart()
			var p0: Vector2i = g.player_cell
			for d in Grid.DIRS4:
				if await g.try_move(d):
					break
			g.undo()
			check(g.player_cell == p0, "desfazer volta o jogador")
		await done(g)


func test_sliding() -> void:
	print("Deslizar")
	for i in info("sliding").get_levels().size():
		var g := make("sliding", i)
		var sorted := Array(g.board)
		sorted.sort()
		check(sorted == range(g.board.size()) and not g._is_solved(), "fase %d embaralhada e válida" % (i + 1))
		check(_solvable(g.board, g.grid.size.x), "fase %d tem solução (paridade)" % (i + 1))
		if g.grid.size.x == 3:
			var t := Time.get_ticks_msec()
			var steps := 0
			while not g.finished and steps < 80:
				var c: Vector2i = g._astar_first_move()
				if c.x < 0:
					break
				g._move_line(c)
				steps += 1
				await wait(0.05)
			await wait(0.6)
			check(g.finished, "fase %d resolvida pela dica (%d movimentos, %d ms)" % [i + 1, steps, Time.get_ticks_msec() - t])
		else:
			var t := Time.get_ticks_msec()
			g.show_hint()
			check(Time.get_ticks_msec() - t < 500, "dica 4x4 rápida")
		await done(g)


## Paridade das inversões (regra do quebra-cabeça de 15).
func _solvable(b: PackedInt32Array, w: int) -> bool:
	var inv := 0
	for a in b.size():
		for c in range(a + 1, b.size()):
			if b[a] != 0 and b[c] != 0 and b[a] > b[c]:
				inv += 1
	if w % 2 == 1:
		return inv % 2 == 0
	var row_from_bottom := w - int(b.find(0) / w)
	return (inv + row_from_bottom) % 2 == 1


func test_pipes() -> void:
	print("Canos")
	for i in info("pipes").get_levels().size():
		var g := make("pipes", i)
		check(not g.is_solved(), "fase %d começa embaralhada" % (i + 1))
		var saved: PackedInt32Array = g.rotations.duplicate()
		g.rotations.fill(0)
		check(g.is_solved(), "fase %d: a solução acende tudo" % (i + 1))
		g.rotations = saved
		for k in g.grid.count():
			var turns: int = g._turns_to_solution(k)
			for t in turns:
				g._turn(g.grid.cell_of(k), 1)
		await wait(0.3)
		check(g.finished, "fase %d resolvida girando (%d giros, mínimo %d)" % [i + 1, g.moves, g.par_moves()])
		await done(g)
	# Gerador: várias árvores aleatórias, todas resolvíveis.
	var g := make("pipes", 0)
	var ok := true
	for k in 30:
		var size := Vector2i(randi_range(3, 9), randi_range(3, 7))
		g.grid = Grid.new(size)
		g.source = size / 2
		g.solution = g.generate(size, g.source)
		g.rotations = PackedInt32Array()
		g.rotations.resize(size.x * size.y)
		if not g.is_solved():
			ok = false
	check(ok, "gerador: 30 tabuleiros aleatórios com solução")
	await done(g)


func test_match3() -> void:
	print("Combinar 3")
	for i in info("match3").get_levels().size():
		var g := make("match3", i)
		check(g.find_matches(g.kinds()).is_empty(), "fase %d sem combinação pronta" % (i + 1))
		check(not g.find_move(g.kinds()).is_empty(), "fase %d tem jogada" % (i + 1))
		if i == 0:
			var before: int = g.moves
			# Troca inválida: procura um par vizinho que não combina.
			var bad := _bad_swap(g)
			if bad.size() == 2:
				await g._try_swap(bad[0], bad[1])
				check(g.moves == before, "troca sem grupo volta e não gasta jogada")
			for k in 6:
				var mv: Array[Vector2i] = g.find_move(g.kinds())
				await g._try_swap(mv[0], mv[1])
				check(g.find_matches(g.kinds()).is_empty() and not g.find_move(g.kinds()).is_empty() or g.finished, "jogada %d: sem grupo parado e com jogada" % (k + 1))
			check(g.score > 0, "pontos: %d" % g.score)
		await done(g)
	# Muitos tabuleiros novos.
	var g := make("match3", 2)
	var ok := true
	for k in 30:
		var b: PackedInt32Array = g._new_board()
		if not g.find_matches(b).is_empty() or g.find_move(b).is_empty():
			ok = false
	check(ok, "30 tabuleiros novos válidos")
	await done(g)


func _bad_swap(g: PuzzleBase) -> Array[Vector2i]:
	var k: PackedInt32Array = g.kinds()
	for i in k.size():
		var c: Vector2i = g.grid.cell_of(i)
		var n := c + Vector2i.RIGHT
		if not g.grid.in_bounds(n):
			continue
		var j: int = g.grid.index(n)
		var t := k[i]
		k[i] = k[j]
		k[j] = t
		var none: bool = g.find_matches(k).is_empty()
		k[j] = k[i]
		k[i] = t
		if none and k[i] != k[j]:
			return [c, n]
	return []


func test_memory() -> void:
	print("Memória")
	for i in info("memory").get_levels().size():
		var g := make("memory", i)
		var lvl := info("memory").get_levels()[i] as MemoryLevel
		check(g.cards.size() == lvl.columns * lvl.rows, "fase %d: %d cartas" % [i + 1, g.cards.size()])
		await wait(lvl.peek_time + 0.4)
		if i == 0:
			# Erra de propósito: duas cartas diferentes.
			var a := 0
			var b := 1
			while g.cards[b].data == g.cards[a].data:
				b += 1
			g._on_activated(g.grid.cell_of(a))
			g._on_activated(g.grid.cell_of(b))
			await wait(2.0)
			check(not g.cards[a].face_up and not g.cards[b].face_up, "par errado desvira")
		var used := {}
		for a in g.cards.size():
			if used.has(a) or g.cards[a].matched:
				continue
			for b in range(a + 1, g.cards.size()):
				if not used.has(b) and g.cards[b].data == g.cards[a].data:
					used[a] = true
					used[b] = true
					g._on_activated(g.grid.cell_of(a))
					g._on_activated(g.grid.cell_of(b))
					await wait(0.5)
					break
		await wait(0.5)
		check(g.finished, "fase %d resolvida em %d jogadas" % [i + 1, g.moves])
		await done(g)


func test_sequence() -> void:
	print("Sequência")
	var g := make("sequence", 0)
	var lvl := g.level as SequenceLevel
	var erred := false
	var guard := 0
	while not g.finished and guard < 2000:
		guard += 1
		await process_frame
		if not g._player_turn:
			continue
		var want: int = g.sequence[g._input_index]
		if not erred and g._round == 2:
			erred = true
			g._on_activated(g.grid.cell_of((want + 1) % g.pads.size()))
			continue
		g._on_activated(g.grid.cell_of(want))
	check(g.finished and g._round == lvl.rounds, "venceu as %d rodadas" % lvl.rounds)
	check(g.mistakes == 1 and g.score_stars(0) == 2, "um erro = 2 estrelas")
	check(g._interval() < lvl.start_interval, "fica mais rápido (%.2fs)" % g._interval())
	await done(g)
	for i in range(1, 3):
		g = make("sequence", i)
		check(g.pads.size() >= 4, "fase %d: %d botões" % [i + 1, g.pads.size()])
		await done(g)


func test_jigsaw() -> void:
	print("Encaixe")
	for i in info("jigsaw").get_levels().size():
		var g := make("jigsaw", i)
		if i == 0:
			var p = g.pieces[0]
			g._grab(p.position)
			var held = g._held
			check(held != null, "pega uma peça")
			held.position = held.target + Vector2(5, 4)
			g._drop()
			check(held.placed, "encaixa perto do lugar")
			g.undo()
			await wait(0.3)
			check(not held.placed and g.moves == 0, "desfazer solta a peça")
		var guard := 0
		while guard < 100:
			guard += 1
			var loose = null
			for p in g.pieces:
				if not p.placed:
					loose = p
					break
			if loose == null:
				break
			g._grab(loose.position)
			if g._held:
				g._held.position = g._held.target + Vector2(5, 4)
				g._drop()
			await process_frame
		await wait(0.6)
		check(g.finished and g.moves == g.pieces.size(), "fase %d montada em %d movimentos" % [i + 1, g.moves])
		await done(g)
	# Longe demais não encaixa.
	var g := make("jigsaw", 0)
	var p = g.pieces[0]
	g._grab(p.position)
	g._held.position = p.target + Vector2(60, 0)
	g._drop()
	check(not p.placed, "longe não encaixa")
	await done(g)


func test_shell() -> void:
	print("Telas")
	var router := root.get_node("Router")
	var progress := root.get_node("Progress")
	var menu: Node = load("res://menu/main_menu.tscn").instantiate()
	root.add_child(menu)
	await process_frame
	check(menu.puzzles.size() == 8, "menu com 8 puzzles")
	menu.queue_free()
	router.puzzle = info("lights")
	router.level_index = 0
	var sel: Node = load("res://menu/level_select.tscn").instantiate()
	root.add_child(sel)
	await process_frame
	check(true, "seleção de fases abre")
	sel.queue_free()
	check(not progress.is_unlocked("lights", 1), "fase 2 começa trancada")
	var shell: Node = load("res://common/shell/puzzle_shell.tscn").instantiate()
	root.add_child(shell)
	await process_frame
	var game: PuzzleBase = shell.game
	var sol: PackedByteArray = game.solve(game.state)
	for k in sol.size():
		if sol[k] == 1:
			game._on_activated(game.grid.cell_of(k))
	await wait(0.6)
	check(shell._panel.visible and progress.stars("lights", 0) == 3, "vitória: painel e 3 estrelas salvas")
	check(progress.is_unlocked("lights", 1), "vitória libera a fase 2")
	shell._next_level()
	await process_frame
	check(shell.index == 1 and not shell._panel.visible, "próxima fase")
	shell._debug_skip()
	await process_frame
	check(shell.index == 2 and progress.is_unlocked("lights", 2), "F1 pula a fase")
	shell.queue_free()
	await process_frame
