extends PuzzleBase
## Empurrar caixas (estilo Sokoban): leve todas as caixas até os alvos.
## Setas/WASD/controle andam; com o mouse, clique numa casa para ir até lá
## ou numa casa vizinha para empurrar. Fases em texto com as letras padrão.

## Tempo de um passo (s).
@export var step_time: float = 0.09


class Board:
	extends Node2D
	var grid: Grid
	var walls: Dictionary = {}
	var floor_cells: Dictionary = {}
	var targets: Dictionary = {}

	func _draw() -> void:
		for c: Vector2i in floor_cells:
			var r := grid.cell_rect(c)
			draw_rect(r, Color(0.2, 0.2, 0.26) if (c.x + c.y) % 2 == 0 else Color(0.22, 0.22, 0.29))
		for c: Vector2i in targets:
			var p := grid.cell_to_pos(c)
			draw_circle(p, grid.cell_size.x * 0.22, Color(1, 0.4, 0.4, 0.35))
			draw_arc(p, grid.cell_size.x * 0.22, 0, TAU, 20, Color(1, 0.45, 0.45), 2.0)
		for c: Vector2i in walls:
			var r := grid.cell_rect(c)
			draw_rect(r, Color(0.42, 0.38, 0.48))
			draw_rect(Rect2(r.position + Vector2(0, r.size.y * 0.75), Vector2(r.size.x, r.size.y * 0.25)), Color(0.3, 0.27, 0.35))


class Box:
	extends Node2D
	var size: float
	var on_target: bool = false:
		set(value):
			on_target = value
			queue_redraw()
	var hint_dir: Vector2i = Vector2i.ZERO

	func _draw() -> void:
		var s := size * 0.8
		var r := Rect2(-Vector2(s, s) / 2.0, Vector2(s, s))
		var col := Color(0.4, 0.85, 0.5) if on_target else Color(0.85, 0.6, 0.3)
		draw_rect(r.grow(1), Color(0, 0, 0, 0.6))
		draw_rect(r, col)
		draw_rect(r.grow(-3), col.darkened(0.3), false, 2.0)
		draw_line(r.position + Vector2(3, 3), r.end - Vector2(3, 3), col.darkened(0.3), 2.0)
		if hint_dir != Vector2i.ZERO:
			var d := Vector2(hint_dir)
			var tip := d * s * 0.85
			draw_line(d * s * 0.3, tip, Color(0.4, 1, 0.6), 3.0)
			draw_colored_polygon(PackedVector2Array([tip + d * 5, tip + d.orthogonal() * 4, tip - d.orthogonal() * 4]), Color(0.4, 1, 0.6))


class Pusher:
	extends Node2D
	var size: float

	func _draw() -> void:
		draw_circle(Vector2.ZERO, size * 0.32, Color(0.05, 0.05, 0.08))
		draw_circle(Vector2.ZERO, size * 0.28, Color(0.35, 0.75, 1))
		draw_circle(Vector2(-size * 0.08, -size * 0.06), size * 0.05, Color.BLACK)
		draw_circle(Vector2(size * 0.08, -size * 0.06), size * 0.05, Color.BLACK)


var grid: Grid
var board: Board
var player: Pusher
var player_cell: Vector2i
var boxes: Array[Vector2i] = []
var box_nodes: Array[Box] = []
var cursor: GridCursor
var _walking: bool = false


func _setup() -> void:
	var size := Vector2i(level.map_width(), level.map.size())
	grid = Grid.fit(size, area, 40.0)
	board = Board.new()
	board.grid = grid
	add_child(board)
	boxes.clear()
	box_nodes.clear()
	for c in grid.cells():
		var ch := level.char_at(c)
		if ch == "#":
			board.walls[c] = true
		if ch in [".", "*", "+"]:
			board.targets[c] = true
		if ch in ["$", "*"]:
			boxes.append(c)
		if ch in ["@", "+"]:
			player_cell = c
	# Chão = tudo que o jogador alcança sem passar por parede.
	var open: Array[Vector2i] = [player_cell]
	board.floor_cells[player_cell] = true
	while not open.is_empty():
		var c: Vector2i = open.pop_back()
		for n in grid.neighbors4(c):
			if not board.walls.has(n) and not board.floor_cells.has(n):
				board.floor_cells[n] = true
				open.append(n)
	for b in boxes:
		var node := Box.new()
		node.size = grid.cell_size.x
		node.position = grid.cell_to_pos(b)
		add_child(node)
		box_nodes.append(node)
	player = Pusher.new()
	player.size = grid.cell_size.x
	player.position = grid.cell_to_pos(player_cell)
	add_child(player)
	cursor = GridCursor.new()
	cursor.grid = grid
	cursor.use_keys = false  # as setas andam com o jogador
	cursor.activated.connect(_on_click)
	add_child(cursor)
	_refresh_boxes()


func get_state() -> Variant:
	return {"player": player_cell, "boxes": boxes.duplicate()}


func set_state(s: Variant) -> void:
	player_cell = s.player
	boxes = (s.boxes as Array[Vector2i]).duplicate()
	TweenFx.slide(player, grid.cell_to_pos(player_cell), step_time)
	for i in boxes.size():
		TweenFx.slide(box_nodes[i], grid.cell_to_pos(boxes[i]), step_time)
	_refresh_boxes()


func _unhandled_input(event: InputEvent) -> void:
	if finished:
		return
	for pair: Array in [["move_left", Grid.LEFT], ["move_right", Grid.RIGHT], ["move_up", Grid.UP], ["move_down", Grid.DOWN]]:
		if event.is_action_pressed(pair[0], true):
			get_viewport().set_input_as_handled()
			_walking = false
			if not busy:
				try_move(pair[1])
			return


## Tenta andar (e empurrar) numa direção. Devolve true se andou.
func try_move(d: Vector2i) -> bool:
	var next := player_cell + d
	if board.walls.has(next) or not board.floor_cells.has(next):
		TweenFx.shake(player, 2.0)
		sound("wrong")
		return false
	var bi := boxes.find(next)
	if bi >= 0:
		var beyond := next + d
		if board.walls.has(beyond) or boxes.has(beyond) or not board.floor_cells.has(beyond):
			TweenFx.shake(box_nodes[bi], 2.0)
			sound("wrong")
			return false
		record()
		boxes[bi] = beyond
		TweenFx.slide(box_nodes[bi], grid.cell_to_pos(beyond), step_time)
		if board.targets.has(beyond):
			sound("correct")
			TweenFx.pop(box_nodes[bi], 1.15)
		else:
			sound("move", 0.8)
	else:
		record()
		sound("move", 1.0 + randf() * 0.1)
	player_cell = next
	add_move()
	busy = true
	await TweenFx.slide(player, grid.cell_to_pos(next), step_time).finished
	busy = false
	_refresh_boxes()
	if _solved():
		win()
	return true


func _on_click(cell: Vector2i) -> void:
	if finished or busy:
		return
	var diff := cell - player_cell
	if absi(diff.x) + absi(diff.y) == 1:
		try_move(diff)
		return
	var path := _path_to(cell)
	if path.is_empty():
		sound("wrong")
		TweenFx.shake(player, 2.0)
		return
	_walking = true
	for d in path:
		if not _walking or finished:
			break
		if not await try_move(d):
			break
	_walking = false


## Caminho sem empurrar caixas (busca em largura). Lista de direções.
func _path_to(goal: Vector2i) -> Array[Vector2i]:
	var came := {player_cell: player_cell}
	var queue: Array[Vector2i] = [player_cell]
	while not queue.is_empty():
		var c: Vector2i = queue.pop_front()
		if c == goal:
			break
		for d in Grid.DIRS4:
			var n := c + d
			if board.floor_cells.has(n) and not boxes.has(n) and not came.has(n):
				came[n] = c
				queue.append(n)
	if not came.has(goal) or goal == player_cell:
		return []
	var dirs: Array[Vector2i] = []
	var c := goal
	while c != player_cell:
		var prev: Vector2i = came[c]
		dirs.push_front(c - prev)
		c = prev
	return dirs


func _refresh_boxes() -> void:
	for i in boxes.size():
		box_nodes[i].on_target = board.targets.has(boxes[i])
		box_nodes[i].hint_dir = Vector2i.ZERO
		box_nodes[i].queue_redraw()


func _solved() -> bool:
	for b in boxes:
		if not board.targets.has(b):
			return false
	return true


## Dica: mostra qual caixa empurrar e para onde (solucionador limitado).
func show_hint() -> void:
	var push := solve_first_push(player_cell, boxes)
	if push.is_empty():
		sound("wrong")
		return
	var bi := boxes.find(push.box)
	box_nodes[bi].hint_dir = push.dir
	box_nodes[bi].queue_redraw()
	TweenFx.pop(box_nodes[bi], 1.15)


## Busca em largura por empurrões. Devolve {box, dir} do primeiro empurrão
## de uma solução, ou {} se não achar (ou passar do limite).
func solve_first_push(start_player: Vector2i, start_boxes: Array[Vector2i], limit: int = 40000) -> Dictionary:
	var start_key := _key(start_player, start_boxes)
	var seen := {start_key: true}
	var queue: Array = [[start_player, start_boxes.duplicate(), {}]]
	var head := 0
	while head < queue.size() and seen.size() < limit:
		var item: Array = queue[head]
		head += 1
		var pc: Vector2i = item[0]
		var bx: Array[Vector2i] = item[1]
		var first: Dictionary = item[2]
		var reach := _reachable(pc, bx)
		for bi in bx.size():
			for d in Grid.DIRS4:
				var from := bx[bi] - d
				var to := bx[bi] + d
				if not reach.has(from) or not board.floor_cells.has(to) or bx.has(to):
					continue
				if _dead_corner(to):
					continue
				var nb := bx.duplicate()
				nb[bi] = to
				var key := _key(bx[bi], nb)
				if seen.has(key):
					continue
				seen[key] = true
				var f := first if not first.is_empty() else {"box": bx[bi], "dir": d}
				var done := true
				for b in nb:
					if not board.targets.has(b):
						done = false
						break
				if done:
					return f
				queue.append([bx[bi], nb, f])
	return {}


func _reachable(from: Vector2i, bx: Array[Vector2i]) -> Dictionary:
	var seen := {from: true}
	var stack: Array[Vector2i] = [from]
	while not stack.is_empty():
		var c: Vector2i = stack.pop_back()
		for d in Grid.DIRS4:
			var n := c + d
			if board.floor_cells.has(n) and not bx.has(n) and not seen.has(n):
				seen[n] = true
				stack.append(n)
	return seen


## Estado sem depender de onde o jogador está dentro da área que alcança.
func _key(pc: Vector2i, bx: Array[Vector2i]) -> String:
	var reach := _reachable(pc, bx)
	var low := pc
	for c: Vector2i in reach:
		if c.y < low.y or (c.y == low.y and c.x < low.x):
			low = c
	var sorted := bx.duplicate()
	sorted.sort()
	return str(low) + str(sorted)


## Caixa num canto que não é alvo nunca mais sai.
func _dead_corner(c: Vector2i) -> bool:
	if board.targets.has(c):
		return false
	var wall := func(x: Vector2i) -> bool: return not board.floor_cells.has(x)
	return (wall.call(c + Grid.UP) or wall.call(c + Grid.DOWN)) and (wall.call(c + Grid.LEFT) or wall.call(c + Grid.RIGHT))
