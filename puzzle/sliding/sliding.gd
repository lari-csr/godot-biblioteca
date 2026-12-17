extends PuzzleBase
## Deslizar peças (quebra-cabeça de 15): leve as peças para a ordem certa.
## O embaralhamento é feito com movimentos válidos a partir da solução,
## então sempre dá para resolver. Peças com número ou pedaço de imagem.

## Tempo de deslizar uma peça (s).
@export var slide_time: float = 0.1


class Tile:
	extends Node2D
	var value: int
	var size: Vector2
	var texture: Texture2D
	var region: Rect2
	var show_number: bool = true
	var correct: bool = false
	var hinted: bool = false

	func _draw() -> void:
		var r := Rect2(-size / 2.0, size)
		draw_rect(r.grow(1), Color(0, 0, 0, 0.6))
		if texture:
			draw_texture_rect_region(texture, r, region)
		else:
			draw_rect(r, Color(0.3, 0.5, 0.85) if not correct else Color(0.3, 0.7, 0.5))
			draw_rect(r.grow(-3), Color(1, 1, 1, 0.15), false, 2.0)
		if show_number:
			var font := ThemeDB.fallback_font
			var fs := int(size.y * (0.4 if not texture else 0.22))
			var text := str(value)
			var w := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
			var at := Vector2(-w / 2.0, fs * 0.35) if not texture else r.position + Vector2(3, fs)
			draw_string_outline(font, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, 4, Color(0, 0, 0, 0.8))
			draw_string(font, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color.WHITE)
		if hinted:
			draw_rect(r.grow(1), Color(0.4, 1, 0.6), false, 3.0)


var grid: Grid
var cursor: GridCursor
## Valor em cada célula (0 = buraco). Resolvido: 1, 2, 3..., 0 no fim.
var board: PackedInt32Array = PackedInt32Array()
var tiles: Dictionary = {}  # valor -> Tile
var _texture: Texture2D


func _setup() -> void:
	var n := level.opt_int("size", 3)
	grid = Grid.fit(Vector2i(n, n), area, 70.0)
	_texture = null
	if level.opt_bool("image"):
		_texture = ProceduralArt.make(Vector2i(grid.pixel_rect().size), level.opt_int("seed", 1))
	board.resize(n * n)
	for i in n * n:
		board[i] = (i + 1) % (n * n)
	tiles.clear()
	for i in n * n - 1:
		var t := Tile.new()
		t.value = i + 1
		t.size = grid.cell_size - Vector2(2, 2)
		t.texture = _texture
		t.region = Rect2(Vector2(grid.cell_of(i)) * grid.cell_size, grid.cell_size)
		t.show_number = not _texture or level.opt_bool("numbers")
		add_child(t)
		tiles[i + 1] = t
	_shuffle(level.opt_int("shuffle", 50))
	_place(true)
	cursor = GridCursor.new()
	cursor.grid = grid
	cursor.use_keys = false  # as setas movem as peças
	cursor.activated.connect(_on_click)
	add_child(cursor)


## Embaralha com movimentos válidos (nunca desfaz o anterior). Sempre tem solução.
func _shuffle(count: int) -> void:
	var last := Vector2i.ZERO
	for attempt in 10:
		for k in count:
			var gap := grid.cell_of(board.find(0))
			var options: Array[Vector2i] = []
			for d in Grid.DIRS4:
				if grid.in_bounds(gap + d) and d != -last:
					options.append(d)
			var d: Vector2i = options.pick_random()
			_swap(gap, gap + d)
			last = d
		if not _is_solved():
			return


func _swap(a: Vector2i, b: Vector2i) -> void:
	var ia := grid.index(a)
	var ib := grid.index(b)
	var t := board[ia]
	board[ia] = board[ib]
	board[ib] = t


func _place(instant: bool) -> void:
	for i in board.size():
		var v := board[i]
		if v == 0:
			continue
		var t: Tile = tiles[v]
		var to := grid.cell_to_pos(grid.cell_of(i))
		t.correct = v == i + 1
		t.hinted = false
		t.queue_redraw()
		if instant:
			t.position = to
		elif t.position != to:
			TweenFx.slide(t, to, slide_time)


func get_state() -> Variant:
	return board.duplicate()


func set_state(s: Variant) -> void:
	board = (s as PackedInt32Array).duplicate()
	_place(false)


func _unhandled_input(event: InputEvent) -> void:
	if finished or busy:
		return
	# A seta move a peça que está do lado do buraco, na direção da seta.
	for pair: Array in [["move_left", Grid.LEFT], ["move_right", Grid.RIGHT], ["move_up", Grid.UP], ["move_down", Grid.DOWN]]:
		if event.is_action_pressed(pair[0], true):
			get_viewport().set_input_as_handled()
			var gap := grid.cell_of(board.find(0))
			var from: Vector2i = gap - pair[1]
			if grid.in_bounds(from):
				_move_line(from)
			else:
				sound("wrong")
			return


## Clique: move a peça (e as que estão entre ela e o buraco, na mesma linha ou coluna).
func _on_click(cell: Vector2i) -> void:
	if finished or busy:
		return
	var gap := grid.cell_of(board.find(0))
	if cell == gap:
		return
	if cell.x != gap.x and cell.y != gap.y:
		TweenFx.shake(tiles[board[grid.index(cell)]], 3.0)
		sound("wrong")
		return
	_move_line(cell)


func _move_line(cell: Vector2i) -> void:
	var gap := grid.cell_of(board.find(0))
	var step := Vector2i(signi(cell.x - gap.x), signi(cell.y - gap.y))
	record()
	while gap != cell:
		_swap(gap, gap + step)
		gap += step
	add_move()
	sound("move", 0.9 + randf() * 0.2)
	_place(false)
	if _is_solved():
		busy = true
		await get_tree().create_timer(slide_time + 0.2).timeout
		busy = false
		win()


func _is_solved() -> bool:
	for i in board.size() - 1:
		if board[i] != i + 1:
			return false
	return true


## Dica: marca a peça a mover. 3x3: caminho mínimo (A*); maior: escolha gulosa.
func show_hint() -> void:
	var gap := grid.cell_of(board.find(0))
	var best := Vector2i(-1, -1)
	if grid.size.x == 3:
		best = _astar_first_move()
	if best.x < 0:
		var best_score := INF
		for d in Grid.DIRS4:
			var from := gap + d
			if not grid.in_bounds(from):
				continue
			_swap(gap, from)
			var score := _distance(board)
			_swap(gap, from)
			if score < best_score:
				best_score = score
				best = from
	if best.x >= 0:
		var t: Tile = tiles[board[grid.index(best)]]
		t.hinted = true
		t.queue_redraw()
		TweenFx.pop(t, 1.1)


## Soma das distâncias de cada peça até o lugar certo.
func _distance(b: PackedInt32Array) -> float:
	var total := 0.0
	for i in b.size():
		if b[i] != 0:
			var goal := grid.cell_of(b[i] - 1)
			var c := grid.cell_of(i)
			total += absi(goal.x - c.x) + absi(goal.y - c.y)
	return total


## A* limitado para 3x3: devolve a célula da peça do primeiro movimento.
## A lista aberta fica em "baldes" por custo (f), para achar o menor rápido.
func _astar_first_move(limit: int = 30000) -> Vector2i:
	if _is_solved():
		return Vector2i(-1, -1)
	var buckets := {}  # f -> lista de [g, tabuleiro, primeiro movimento]
	var f0 := int(_distance(board))
	buckets[f0] = [[0, board.duplicate(), Vector2i(-1, -1)]]
	var f := f0
	var seen := {board: true}
	var expanded := 0
	while expanded < limit and f < 200:
		var list: Array = buckets.get(f, [])
		if list.is_empty():
			f += 1
			continue
		var item: Array = list.pop_back()
		expanded += 1
		var g: int = item[0]
		var b: PackedInt32Array = item[1]
		var gi := b.find(0)
		var gap := grid.cell_of(gi)
		for d in Grid.DIRS4:
			var from := gap + d
			if not grid.in_bounds(from):
				continue
			var nb := b.duplicate()
			var fi := grid.index(from)
			nb[gi] = nb[fi]
			nb[fi] = 0
			if seen.has(nb):
				continue
			seen[nb] = true
			var first: Vector2i = item[2] if item[2].x >= 0 else from
			var h := int(_distance(nb))
			if h == 0:
				return first
			var nf := g + 1 + h
			if not buckets.has(nf):
				buckets[nf] = []
			buckets[nf].append([g + 1, nb, first])
			f = mini(f, nf)
	return Vector2i(-1, -1)
