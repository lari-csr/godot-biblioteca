extends PuzzleBase
## Luzes: clicar inverte a peça e as vizinhas (cima, baixo, lados).
## O objetivo é apagar todas. Fases em texto: # acesa, . apagada.
## O jogo resolve a fase (eliminação de Gauss em GF(2)) para a dica e as estrelas.


class Light:
	extends Node2D
	var size: Vector2
	var on: bool = false
	var glow: float = 0.0:
		set(value):
			glow = value
			queue_redraw()
	var hinted: bool = false

	func _draw() -> void:
		var r := Rect2(-size / 2.0, size)
		draw_rect(r.grow(1), Color(0, 0, 0, 0.6))
		var off := Color(0.16, 0.18, 0.26)
		var lit := Color(1, 0.85, 0.35)
		draw_rect(r, off.lerp(lit, glow))
		draw_rect(r.grow(-3), off.lightened(0.1).lerp(Color(1, 0.95, 0.7), glow), false, 1.5)
		if hinted:
			draw_rect(r.grow(2), Color(0.4, 1, 0.6), false, 3.0)


var grid: Grid
var cursor: GridCursor
var tiles: Array[Light] = []
var state: PackedByteArray = PackedByteArray()
var _par: int = 0


func _setup() -> void:
	var size := Vector2i(level.map_width(), level.map.size())
	grid = Grid.fit(size, area, 56.0)
	state.resize(grid.count())
	tiles.clear()
	for c in grid.cells():
		var t := Light.new()
		t.size = grid.cell_size - Vector2(4, 4)
		t.position = grid.cell_to_pos(c)
		add_child(t)
		tiles.append(t)
		state[grid.index(c)] = 1 if level.char_at(c) == "#" else 0
	cursor = GridCursor.new()
	cursor.grid = grid
	cursor.activated.connect(_on_activated)
	add_child(cursor)
	var sol := solve(state)
	_par = sol.count(1) if not sol.is_empty() else 0
	if sol.is_empty():
		push_warning("Fase de Luzes sem solução: " + level.title)
	_refresh(true)


func par_moves() -> int:
	return _par


func get_state() -> Variant:
	return state.duplicate()


func set_state(s: Variant) -> void:
	state = (s as PackedByteArray).duplicate()
	_refresh(false)


func _on_activated(cell: Vector2i) -> void:
	if finished or busy:
		return
	record()
	_press(cell)
	add_move()
	sound("flip", 0.9 + randf() * 0.2)
	_refresh(false)
	TweenFx.pop(tiles[grid.index(cell)], 1.1)
	if not state.has(1):
		busy = true
		await get_tree().create_timer(0.35).timeout
		busy = false
		win()


func _press(cell: Vector2i) -> void:
	for c in [cell] + grid.neighbors4(cell):
		var i := grid.index(c)
		state[i] = 1 - state[i]


## Anima cada peça até acesa/apagada.
func _refresh(instant: bool) -> void:
	for i in tiles.size():
		var t := tiles[i]
		t.hinted = false
		t.on = state[i] == 1
		var target := 1.0 if t.on else 0.0
		if instant:
			t.glow = target
		elif not is_equal_approx(t.glow, target):
			t.create_tween().tween_property(t, "glow", target, 0.15)


## Dica: acende a borda de uma peça que faz parte da solução.
func show_hint() -> void:
	var sol := solve(state)
	for i in sol.size():
		if sol[i] == 1:
			tiles[i].hinted = true
			tiles[i].queue_redraw()
			TweenFx.pop(tiles[i], 1.15)
			return


## Quais peças clicar para apagar tudo (1 = clicar). Vazio = sem solução.
## Escolhe a solução com menos cliques entre as possíveis (variáveis livres).
func solve(lights: PackedByteArray) -> PackedByteArray:
	var n := grid.count()
	# Matriz aumentada: linha i = quais cliques mudam a peça i, e o estado dela.
	var rows: Array[PackedByteArray] = []
	for i in n:
		var row := PackedByteArray()
		row.resize(n + 1)
		var c := grid.cell_of(i)
		for o in [c] + grid.neighbors4(c):
			row[grid.index(o)] = 1
		row[n] = lights[i]
		rows.append(row)
	var pivots: Array[int] = []
	var r := 0
	for col in n:
		var p := -1
		for k in range(r, n):
			if rows[k][col] == 1:
				p = k
				break
		if p < 0:
			continue
		var tmp := rows[r]
		rows[r] = rows[p]
		rows[p] = tmp
		for k in n:
			if k != r and rows[k][col] == 1:
				for j in n + 1:
					rows[k][j] ^= rows[r][j]
		pivots.append(col)
		r += 1
	for k in range(r, n):
		if rows[k][n] == 1:
			return PackedByteArray()
	var free: Array[int] = []
	for col in n:
		if not col in pivots:
			free.append(col)
	var best := PackedByteArray()
	var combos := 1 << mini(free.size(), 10)
	for mask in combos:
		var x := PackedByteArray()
		x.resize(n)
		for f in free.size():
			if f < 10:
				x[free[f]] = (mask >> f) & 1
		for pr in pivots.size():
			var col := pivots[pr]
			var v := rows[pr][n]
			for f in free:
				v ^= rows[pr][f] & x[f]
			x[col] = v
		if best.is_empty() or x.count(1) < best.count(1):
			best = x
	return best
