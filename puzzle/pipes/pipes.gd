extends PuzzleBase
## Canos: gire as peças para ligar todas à fonte. O fluxo acende o que
## está ligado. Fases prontas (desenho com caracteres de caixa) ou geradas
## ao acaso (árvore aleatória: sempre tem solução).
## Clique gira no sentido horário; botão direito, Q ou X, no anti-horário.

## Bits das ligações de cada peça.
const N := 1
const E := 2
const S := 4
const W := 8
const CHARS := {"─": 10, "│": 5, "┌": 6, "┐": 12, "└": 3, "┘": 9, "├": 7, "┤": 13, "┬": 14, "┴": 11, "┼": 15,
	"╵": 1, "╶": 2, "╷": 4, "╴": 8}


class Pipe:
	extends Node2D
	var size: float
	## Ligações sem girar (o desenho); o nó gira de 90 em 90 graus.
	var base: int
	var lit: float = 0.0:
		set(value):
			lit = value
			queue_redraw()
	var is_source: bool = false
	var hinted: bool = false

	func _draw() -> void:
		var h := size / 2.0
		draw_rect(Rect2(-h, -h, size, size).grow(-1), Color(0.14, 0.15, 0.2))
		if hinted:
			draw_rect(Rect2(-h, -h, size, size).grow(-1), Color(0.4, 1, 0.6), false, 2.0)
		var col := Color(0.4, 0.42, 0.5).lerp(Color(0.35, 0.8, 1), lit)
		var w := size * 0.22
		var dirs := [Vector2.UP, Vector2.RIGHT, Vector2.DOWN, Vector2.LEFT]
		for i in 4:
			if base & (1 << i):
				var d: Vector2 = dirs[i]
				draw_line(Vector2.ZERO, d * h, Color(0, 0, 0, 0.5), w + 3)
				draw_line(Vector2.ZERO, d * h, col, w)
		draw_circle(Vector2.ZERO, w * 0.5 + 1, col)
		if is_source:
			draw_circle(Vector2.ZERO, size * 0.24, Color(0.1, 0.2, 0.4))
			draw_circle(Vector2.ZERO, size * 0.17, Color(0.4, 0.85, 1))


var grid: Grid
var cursor: GridCursor
var pipes: Array[Pipe] = []
## Giro atual de cada peça (0 a 3, horário).
var rotations: PackedInt32Array = PackedInt32Array()
## Ligações da solução (para a dica e o mínimo de giros).
var solution: PackedInt32Array = PackedInt32Array()
var source: Vector2i
var _par: int = 0


static func rotate_mask(m: int, times: int) -> int:
	for i in posmod(times, 4):
		m = ((m << 1) | (m >> 3)) & 15
	return m


func _setup() -> void:
	var size := level.opt_vec2i("random")
	if size != Vector2i.ZERO:
		source = size / 2
		solution = generate(size, source)
	else:
		size = Vector2i(level.map_width(), level.map.size())
		source = level.opt_vec2i("source")
		solution.resize(size.x * size.y)
		for y in size.y:
			for x in size.x:
				solution[y * size.x + x] = CHARS.get(level.char_at(Vector2i(x, y)), 0)
	grid = Grid.fit(size, area, 48.0)
	pipes.clear()
	rotations.resize(grid.count())
	for i in grid.count():
		var p := Pipe.new()
		p.size = grid.cell_size.x
		p.base = solution[i]
		p.is_source = grid.cell_of(i) == source
		p.position = grid.cell_to_pos(grid.cell_of(i))
		p.visible = solution[i] != 0
		add_child(p)
		pipes.append(p)
	# Embaralha os giros até não estar resolvido.
	for attempt in 20:
		for i in grid.count():
			rotations[i] = randi() % 4 if solution[i] != 0 else 0
		if not is_solved():
			break
	_par = 0
	for i in grid.count():
		var k := _turns_to_solution(i)
		_par += mini(k, 4 - k) if k > 0 else 0
	cursor = GridCursor.new()
	cursor.grid = grid
	cursor.activated.connect(_turn.bind(1))
	cursor.alt_activated.connect(_turn.bind(-1))
	add_child(cursor)
	_refresh(true)


## Árvore aleatória ligando todas as células (sempre tem solução).
func generate(size: Vector2i, start: Vector2i) -> PackedInt32Array:
	var g := Grid.new(size)
	var masks := PackedInt32Array()
	masks.resize(size.x * size.y)
	var visited := {start: true}
	var frontier: Array[Vector2i] = [start]
	while not frontier.is_empty():
		# Escolhe uma célula da fronteira ao acaso (dá caminhos com mais curvas).
		var fi := randi() % frontier.size()
		var c := frontier[fi]
		var options: Array[int] = []
		for di in 4:
			var n := c + Grid.DIRS4[di]
			if g.in_bounds(n) and not visited.has(n):
				options.append(di)
		if options.is_empty():
			frontier.remove_at(fi)
			continue
		var di: int = options.pick_random()
		var n := c + Grid.DIRS4[di]
		masks[g.index(c)] |= 1 << di
		masks[g.index(n)] |= 1 << ((di + 2) % 4)
		visited[n] = true
		frontier.append(n)
	return masks


func mask_at(i: int) -> int:
	return rotate_mask(solution[i], rotations[i])


## Quantos giros horários faltam para a peça i ficar como na solução.
func _turns_to_solution(i: int) -> int:
	for k in 4:
		if rotate_mask(mask_at(i), k) == solution[i]:
			return k
	return 0


## Células ligadas à fonte (ligação dos dois lados).
func connected() -> Dictionary:
	var lit := {source: true}
	var stack: Array[Vector2i] = [source]
	while not stack.is_empty():
		var c: Vector2i = stack.pop_back()
		var m := mask_at(grid.index(c))
		for di in 4:
			if not m & (1 << di):
				continue
			var n := c + Grid.DIRS4[di]
			if not grid.in_bounds(n) or lit.has(n):
				continue
			if mask_at(grid.index(n)) & (1 << ((di + 2) % 4)):
				lit[n] = true
				stack.append(n)
	return lit


## Resolvido: todas as peças acesas e nenhuma ponta solta.
func is_solved() -> bool:
	var lit := connected()
	for i in grid.count():
		if solution[i] == 0:
			continue
		var c := grid.cell_of(i)
		if not lit.has(c):
			return false
		var m := mask_at(i)
		for di in 4:
			if m & (1 << di):
				var n := c + Grid.DIRS4[di]
				if not grid.in_bounds(n) or not mask_at(grid.index(n)) & (1 << ((di + 2) % 4)):
					return false
	return true


func _turn(cell: Vector2i, dir: int) -> void:
	var i := grid.index(cell)
	if finished or busy or solution[i] == 0:
		return
	record()
	rotations[i] = posmod(rotations[i] + dir, 4)
	add_move()
	sound("rotate", 1.0 if dir > 0 else 0.85)
	var p := pipes[i]
	# Gira a partir do ângulo atual (sem dar a volta inteira de 3 para 0).
	TweenFx.spin(p, p.rotation + dir * PI / 2.0, 0.15)
	_refresh(false)
	if is_solved():
		busy = true
		await get_tree().create_timer(0.3).timeout
		busy = false
		win()


func _refresh(instant: bool) -> void:
	var lit := connected()
	for i in grid.count():
		var p := pipes[i]
		p.hinted = false
		if instant:
			p.rotation = rotations[i] * PI / 2.0
		var target := 1.0 if lit.has(grid.cell_of(i)) else 0.0
		if instant:
			p.lit = target
		elif not is_equal_approx(p.lit, target):
			p.create_tween().tween_property(p, "lit", target, 0.2)


func get_state() -> Variant:
	return rotations.duplicate()


func set_state(s: Variant) -> void:
	rotations = (s as PackedInt32Array).duplicate()
	for i in grid.count():
		var p := pipes[i]
		# Menor giro até o ângulo guardado.
		var target := rotations[i] * PI / 2.0
		var diff := wrapf(target - p.rotation, -PI, PI)
		TweenFx.spin(p, p.rotation + diff, 0.12)
	_refresh(false)


func par_moves() -> int:
	return _par


## Dica: marca uma peça que ainda não está no giro da solução.
func show_hint() -> void:
	for i in grid.count():
		if solution[i] != 0 and _turns_to_solution(i) != 0:
			pipes[i].hinted = true
			pipes[i].queue_redraw()
			TweenFx.pop(pipes[i], 1.12)
			return
