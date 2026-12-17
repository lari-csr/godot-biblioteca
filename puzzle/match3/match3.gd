extends PuzzleBase
## Combinar 3: troque peças vizinhas para formar linhas de 3 ou mais.
## Os grupos somem, as peças caem, novas aparecem e as cadeias dão combo.
## O tabuleiro começa sem combinações prontas e é embaralhado quando
## não há jogada possível. Mouse: clique e clique na vizinha, ou arraste.

const COLORS: Array[Color] = [Color(0.95, 0.3, 0.35), Color(0.3, 0.8, 0.4), Color(0.3, 0.55, 1),
	Color(1, 0.8, 0.25), Color(0.75, 0.4, 0.95), Color(1, 0.55, 0.2)]
const SIDES: Array[int] = [0, 4, 3, 6, 5, 8]
## Tempo da troca (s).
@export var swap_time: float = 0.14
## Tempo da queda (s).
@export var fall_time: float = 0.22


class Gem:
	extends Node2D
	var kind: int
	var size: float
	var selected: bool = false
	var hinted: bool = false

	func _draw() -> void:
		var r := size * 0.38
		var n: int = SIDES[kind] if SIDES[kind] >= 3 else 18
		var pts := PackedVector2Array()
		var outline := PackedVector2Array()
		for i in n:
			var a := -PI / 2.0 + TAU * i / n + (PI / 4.0 if n == 4 else 0.0)
			pts.append(Vector2(cos(a), sin(a)) * r)
			outline.append(Vector2(cos(a), sin(a)) * (r + 1.5))
		if selected or hinted:
			draw_circle(Vector2.ZERO, size * 0.48, Color(1, 1, 1, 0.25) if selected else Color(0.4, 1, 0.6, 0.35))
		draw_colored_polygon(outline, Color(0, 0, 0, 0.6))
		draw_colored_polygon(pts, COLORS[kind])
		draw_circle(Vector2(-r * 0.3, -r * 0.35), r * 0.18, Color(1, 1, 1, 0.5))


var grid: Grid
var cursor: GridCursor
var gems: Array[Gem] = []  # por índice da célula
var score: int = 0
var combo: int = 0
var _colors: int = 5
var _moves_limit: int = 20
var _goal: int = 1000
var _selected: Vector2i = Vector2i(-1, -1)
var _drag_from: Vector2i = Vector2i(-1, -1)
var _drag_start: Vector2


func _setup() -> void:
	var size := level.opt_vec2i("size", Vector2i(7, 7))
	_colors = clampi(level.opt_int("colors", 5), 3, COLORS.size())
	_moves_limit = level.opt_int("moves", 20)
	_goal = level.opt_int("goal", 1000)
	grid = Grid.fit(size, area, 40.0)
	score = 0
	combo = 0
	_selected = Vector2i(-1, -1)
	var kinds := _new_board()
	gems.clear()
	gems.resize(grid.count())
	for i in grid.count():
		gems[i] = _make_gem(kinds[i], grid.cell_of(i))
	cursor = GridCursor.new()
	cursor.grid = grid
	cursor.use_mouse = false  # o mouse é tratado aqui (clique e arrastar)
	cursor.activated.connect(_on_cell)
	add_child(cursor)
	_update_status()


func _make_gem(kind: int, cell: Vector2i) -> Gem:
	var g := Gem.new()
	g.kind = kind
	g.size = grid.cell_size.x
	g.position = grid.cell_to_pos(cell)
	add_child(g)
	return g


## Tabuleiro sem combinação pronta e com pelo menos uma jogada.
func _new_board() -> PackedInt32Array:
	var k := PackedInt32Array()
	k.resize(grid.count())
	for attempt in 100:
		for i in grid.count():
			var c := grid.cell_of(i)
			var options: Array[int] = []
			for kind in _colors:
				var row := c.x >= 2 and k[i - 1] == kind and k[i - 2] == kind
				var col := c.y >= 2 and k[i - grid.size.x] == kind and k[i - 2 * grid.size.x] == kind
				if not row and not col:
					options.append(kind)
			k[i] = options.pick_random()
		if not find_move(k).is_empty():
			break
	return k


func kinds() -> PackedInt32Array:
	var k := PackedInt32Array()
	k.resize(grid.count())
	for i in grid.count():
		k[i] = gems[i].kind
	return k


func _update_status() -> void:
	var chain := "   Combo x%d!" % combo if combo > 1 else ""
	status_changed.emit("Pontos: %d/%d   Trocas: %d%s" % [score, _goal, _moves_limit - moves, chain])


# --- Entrada ---

func _unhandled_input(event: InputEvent) -> void:
	if finished:
		return
	if event is InputEventMouseButton and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		var c := grid.pos_to_cell(get_local_mouse_position())
		if event.pressed and grid.in_bounds(c):
			get_viewport().set_input_as_handled()
			_drag_from = c
			_drag_start = get_local_mouse_position()
			_on_cell(c)
		elif not event.pressed:
			_drag_from = Vector2i(-1, -1)
		return
	if event is InputEventMouseMotion and _drag_from.x >= 0:
		var delta := get_local_mouse_position() - _drag_start
		if delta.length() > grid.cell_size.x * 0.5:
			var from := _drag_from
			var to := from + Grid.dir_from_vector(delta)
			_drag_from = Vector2i(-1, -1)
			if grid.in_bounds(to) and not busy:
				_try_swap(from, to)
		return
	# Com uma peça escolhida, as setas trocam naquela direção.
	if _selected.x >= 0:
		for pair: Array in [["move_left", Grid.LEFT], ["move_right", Grid.RIGHT], ["move_up", Grid.UP], ["move_down", Grid.DOWN]]:
			if event.is_action_pressed(pair[0]):
				get_viewport().set_input_as_handled()
				var to: Vector2i = _selected + pair[1]
				if grid.in_bounds(to):
					cursor.set_cell(to)
					_try_swap(_selected, to)
				return


func _on_cell(c: Vector2i) -> void:
	if busy or finished:
		return
	if _selected.x < 0:
		_select(c)
		sound("select")
	elif c == _selected:
		_select(Vector2i(-1, -1))
	elif (c - _selected).abs().x + (c - _selected).abs().y == 1:
		_try_swap(_selected, c)
	else:
		_select(c)
		sound("select")


func _select(c: Vector2i) -> void:
	if _selected.x >= 0:
		gems[grid.index(_selected)].selected = false
		gems[grid.index(_selected)].queue_redraw()
	_selected = c
	cursor.use_keys = c.x < 0
	if c.x >= 0:
		gems[grid.index(c)].selected = true
		gems[grid.index(c)].queue_redraw()
		TweenFx.pop(gems[grid.index(c)], 1.1)


# --- Jogada ---

func _try_swap(a: Vector2i, b: Vector2i) -> void:
	if busy or finished or a.x < 0:
		return
	_select(Vector2i(-1, -1))
	_clear_hint()
	busy = true
	_swap(a, b)
	sound("move")
	await _animate_swap(a, b)
	if find_matches(kinds()).is_empty():
		# Troca que não combina: volta e treme.
		_swap(a, b)
		sound("wrong")
		await _animate_swap(a, b)
		TweenFx.shake(gems[grid.index(a)], 3.0)
		TweenFx.shake(gems[grid.index(b)], 3.0)
		busy = false
		return
	add_move()
	combo = 0
	await _resolve()
	busy = false
	if score >= _goal:
		win()
	elif moves >= _moves_limit:
		fail("Acabaram as trocas (%d de %d pontos)." % [score, _goal])


func _swap(a: Vector2i, b: Vector2i) -> void:
	var ia := grid.index(a)
	var ib := grid.index(b)
	var t := gems[ia]
	gems[ia] = gems[ib]
	gems[ib] = t


func _animate_swap(a: Vector2i, b: Vector2i) -> void:
	TweenFx.slide(gems[grid.index(a)], grid.cell_to_pos(a), swap_time)
	await TweenFx.slide(gems[grid.index(b)], grid.cell_to_pos(b), swap_time).finished


## Some com os grupos, faz cair, completa, e repete enquanto houver grupo (combo).
func _resolve() -> void:
	while true:
		var matched := find_matches(kinds())
		if matched.is_empty():
			break
		combo += 1
		score += matched.size() * 10 * combo
		sound("correct", 1.0 + 0.1 * (combo - 1))
		_update_status()
		var tw := create_tween().set_parallel()
		for i: int in matched:
			tw.tween_property(gems[i], "scale", Vector2.ZERO, 0.15)
		await tw.finished
		for i: int in matched:
			gems[i].queue_free()
			gems[i] = null
		await _fall()
	if find_move(kinds()).is_empty():
		await _shuffle()
	_update_status()


## Peças caem para os buracos e novas entram por cima.
func _fall() -> void:
	var tw := create_tween().set_parallel()
	for x in grid.size.x:
		var write := grid.size.y - 1
		for y in range(grid.size.y - 1, -1, -1):
			var g := gems[grid.index(Vector2i(x, y))]
			if g:
				if write != y:
					gems[grid.index(Vector2i(x, write))] = g
					gems[grid.index(Vector2i(x, y))] = null
				tw.tween_property(g, "position", grid.cell_to_pos(Vector2i(x, write)), fall_time) \
					.set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
				write -= 1
		var spawn := 0
		for y in range(write, -1, -1):
			spawn += 1
			var g := _make_gem(randi() % _colors, Vector2i(x, -spawn))
			gems[grid.index(Vector2i(x, y))] = g
			tw.tween_property(g, "position", grid.cell_to_pos(Vector2i(x, y)), fall_time + 0.04 * spawn) \
				.set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	await tw.finished


## Sem jogada possível: embaralha até ter jogada e nenhum grupo pronto.
func _shuffle() -> void:
	status_changed.emit("Sem jogadas: embaralhando...")
	var k := kinds()
	for attempt in 200:
		var arr := Array(k)
		arr.shuffle()
		k = PackedInt32Array(arr)
		if find_matches(k).is_empty() and not find_move(k).is_empty():
			break
	# Reaproveita os nós: cada peça vai para uma célula com o seu tipo.
	var pool := {}
	for g in gems:
		if not pool.has(g.kind):
			pool[g.kind] = []
		pool[g.kind].append(g)
	var tw := create_tween().set_parallel()
	for i in grid.count():
		var g: Gem = pool[k[i]].pop_back() if pool.has(k[i]) and not pool[k[i]].is_empty() else null
		if not g:
			g = _make_gem(k[i], grid.cell_of(i))
		gems[i] = g
		tw.tween_property(g, "position", grid.cell_to_pos(grid.cell_of(i)), 0.4).set_trans(Tween.TRANS_SINE)
	await tw.finished


## Índices das peças em linhas de 3 ou mais.
func find_matches(k: PackedInt32Array) -> Array[int]:
	var hit := {}
	for y in grid.size.y:
		var run := 1
		for x in range(1, grid.size.x + 1):
			var same := x < grid.size.x and k[y * grid.size.x + x] == k[y * grid.size.x + x - 1]
			if same:
				run += 1
			else:
				if run >= 3:
					for j in run:
						hit[y * grid.size.x + x - 1 - j] = true
				run = 1
	for x in grid.size.x:
		var run := 1
		for y in range(1, grid.size.y + 1):
			var same := y < grid.size.y and k[y * grid.size.x + x] == k[(y - 1) * grid.size.x + x]
			if same:
				run += 1
			else:
				if run >= 3:
					for j in run:
						hit[(y - 1 - j) * grid.size.x + x] = true
				run = 1
	var out: Array[int] = []
	for i: int in hit:
		out.append(i)
	return out


## Uma troca que forma grupo: [célula, célula], ou [] se não houver.
func find_move(k: PackedInt32Array) -> Array[Vector2i]:
	for i in grid.count():
		var c := grid.cell_of(i)
		for d in [Grid.RIGHT, Grid.DOWN]:
			var n: Vector2i = c + d
			if not grid.in_bounds(n):
				continue
			var j := grid.index(n)
			var t := k[i]
			k[i] = k[j]
			k[j] = t
			var ok := not find_matches(k).is_empty()
			k[j] = k[i]
			k[i] = t
			if ok:
				return [c, n]
	return []


## Estrelas pelas trocas usadas.
func score_stars(_time: float) -> int:
	var used := float(moves) / _moves_limit
	return 3 if used <= 0.6 else (2 if used <= 0.85 else 1)


func goal_text() -> String:
	return "3★: até %d trocas" % floori(_moves_limit * 0.6)


func show_hint() -> void:
	if busy:
		return
	var m := find_move(kinds())
	for c in m:
		var g := gems[grid.index(c)]
		g.hinted = true
		g.queue_redraw()
		TweenFx.pop(g, 1.15)


func _clear_hint() -> void:
	for g in gems:
		if g and g.hinted:
			g.hinted = false
			g.queue_redraw()
