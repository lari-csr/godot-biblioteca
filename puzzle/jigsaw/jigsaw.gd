extends PuzzleBase
## Encaixe: arraste as peças até o lugar certo; perto o bastante, elas
## encaixam sozinhas. Teclado/controle: um ponteiro anda com as setas e
## o confirmar pega e solta.

## Velocidade do ponteiro no teclado/controle (px/s).
@export var pointer_speed: float = 220.0


class Piece:
	extends Node2D
	var texture: Texture2D
	var region: Rect2
	var size: Vector2
	var target: Vector2
	var placed: bool = false
	var hinted: bool = false

	func _draw() -> void:
		var r := Rect2(-size / 2.0, size)
		if not placed:
			draw_rect(r.grow(2), Color(0, 0, 0, 0.35))
		draw_texture_rect_region(texture, r, region)
		draw_rect(r, Color(0, 0, 0, 0.5) if not placed else Color(1, 1, 1, 0.1), false, 1.0)
		if hinted:
			draw_rect(r.grow(1), Color(0.4, 1, 0.6), false, 3.0)


class Slots:
	extends Node2D
	var rect: Rect2
	var grid: Grid
	var texture: Texture2D
	var hint_cell: Vector2i = Vector2i(-1, -1)

	func _draw() -> void:
		draw_rect(rect.grow(3), Color(0, 0, 0, 0.4))
		# Imagem bem apagada como guia.
		draw_texture_rect(texture, rect, false, Color(1, 1, 1, 0.12))
		for c in grid.cells():
			draw_rect(grid.cell_rect(c), Color(1, 1, 1, 0.15), false, 1.0)
		if hint_cell.x >= 0:
			draw_rect(grid.cell_rect(hint_cell), Color(0.4, 1, 0.6), false, 2.0)


class Pointer:
	extends Node2D

	func _draw() -> void:
		var pts := PackedVector2Array([Vector2(0, 0), Vector2(0, 11), Vector2(3, 8), Vector2(6, 13), Vector2(8, 12), Vector2(5, 7), Vector2(9, 7)])
		draw_colored_polygon(pts, Color.BLACK)
		draw_colored_polygon(pts, Color.WHITE)
		draw_polyline(pts + PackedVector2Array([pts[0]]), Color.BLACK, 1.0)


var grid: Grid
var slots: Slots
var pieces: Array[Piece] = []
var pointer: Pointer
var _held: Piece
var _offset: Vector2
var _snap: float = 14.0
## Tamanho das peças soltas na bandeja (crescem ao pegar).
var _tray_scale: float = 0.5
var _tray: Rect2
var _keys_active: bool = false
## Estado de quando a peça foi pega (para desfazer).
var _before_grab: Variant = null


func _setup() -> void:
	var size := level.opt_vec2i("size", Vector2i(3, 3))
	_snap = level.opt_float("snap", 14.0)
	# Tabuleiro à esquerda, bandeja de peças à direita.
	var board_area := Rect2(area.position, Vector2(area.size.x * 0.52, area.size.y))
	_tray = Rect2(area.position + Vector2(area.size.x * 0.56, 0), Vector2(area.size.x * 0.44, area.size.y))
	var cell := floorf(minf(board_area.size.x / size.x, board_area.size.y / size.y))
	cell = minf(cell, 96.0)
	var px := Vector2(size) * cell
	grid = Grid.new(size, Vector2(cell, cell), (board_area.position + (board_area.size - px) / 2.0).round())
	var tex := ProceduralArt.make(Vector2i(px), level.opt_int("seed", 1))
	slots = Slots.new()
	slots.rect = grid.pixel_rect()
	slots.grid = grid
	slots.texture = tex
	add_child(slots)
	pieces.clear()
	# Peças menores na bandeja, para caberem lado a lado.
	var n := size.x * size.y
	var cols := ceili(sqrt(n))
	var rows := ceili(float(n) / cols)
	var slot := minf(_tray.size.x / cols, _tray.size.y / rows)
	_tray_scale = minf(1.0, slot * 0.85 / cell)
	var order := grid.cells()
	order.shuffle()
	for k in order.size():
		var c: Vector2i = order[k]
		var p := Piece.new()
		p.texture = tex
		p.region = Rect2(Vector2(c) * cell, Vector2(cell, cell))
		p.size = Vector2(cell, cell)
		p.target = grid.cell_to_pos(c)
		var jitter := Vector2(randf_range(-3, 3), randf_range(-3, 3))
		p.position = (_tray.position + Vector2(k % cols + 0.5, k / cols + 0.5) * slot + jitter).round()
		p.scale = Vector2.ONE * _tray_scale
		add_child(p)
		pieces.append(p)
	pointer = Pointer.new()
	pointer.z_index = 100
	pointer.visible = false
	pointer.position = _tray.get_center()
	add_child(pointer)
	_held = null
	_update_status()


func _update_status() -> void:
	var n := 0
	for p in pieces:
		if p.placed:
			n += 1
	status_changed.emit("Encaixadas: %d/%d" % [n, pieces.size()])


func par_moves() -> int:
	return pieces.size()


# --- Entrada ---

func _unhandled_input(event: InputEvent) -> void:
	if finished:
		return
	if event is InputEventMouseMotion:
		_keys_active = false
		pointer.visible = false
		if _held:
			_held.position = get_local_mouse_position() + _offset
	elif event is InputEventMouseButton and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			_grab(get_local_mouse_position())
		else:
			_drop()
	elif event.is_action_pressed("accept"):
		get_viewport().set_input_as_handled()
		_keys_active = true
		pointer.visible = true
		if _held:
			_drop()
		else:
			_grab(pointer.position)


func _process(delta: float) -> void:
	var v := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	if v != Vector2.ZERO and not finished:
		_keys_active = true
		pointer.visible = true
		pointer.position = (pointer.position + v * pointer_speed * delta).clamp(area.position, area.end)
		if _held:
			_held.position = pointer.position + _offset


func _grab(at: Vector2) -> void:
	if busy:
		return
	# Pega a de cima (maior índice de filho = desenhada por último).
	var top: Piece = null
	for p in pieces:
		var s := p.size * p.scale
		if not p.placed and Rect2(p.position - s / 2.0, s).has_point(at):
			if not top or p.get_index() > top.get_index():
				top = p
	if not top:
		return
	_before_grab = get_state()
	_held = top
	# Cresce em volta do ponto pego.
	_offset = (top.position - at) / top.scale.x * 1.05
	move_child(top, -1)
	move_child(pointer, -1)
	top.create_tween().tween_property(top, "scale", Vector2.ONE * 1.05, 0.08)
	top.position = at + _offset
	sound("select")


func _drop() -> void:
	if not _held:
		return
	var p := _held
	_held = null
	# Desfazer volta para antes de pegar a peça.
	if _before_grab != null:
		history.push({"state": _before_grab, "moves": moves})
		_before_grab = null
	add_move()
	_clear_hint()
	if p.position.distance_to(p.target) <= _snap:
		_place(p)
		_update_status()
		if pieces.all(func(x: Piece) -> bool: return x.placed):
			busy = true
			await get_tree().create_timer(0.3).timeout
			busy = false
			win()
	else:
		sound("move", 0.8)
		p.create_tween().tween_property(p, "scale", Vector2.ONE * _tray_scale, 0.1)


func _place(p: Piece) -> void:
	p.placed = true
	# Encaixadas ficam embaixo das soltas.
	move_child(p, slots.get_index() + 1)
	TweenFx.slide(p, p.target, 0.1)
	sound("correct")
	p.scale = Vector2.ONE
	TweenFx.pop(p, 1.08)
	p.queue_redraw()


func get_state() -> Variant:
	var s := []
	for p in pieces:
		s.append([p.position, p.placed])
	return s


func set_state(s: Variant) -> void:
	var arr: Array = s
	for i in pieces.size():
		var p := pieces[i]
		var was := p.placed
		p.placed = arr[i][1]
		TweenFx.slide(p, arr[i][0], 0.15)
		if was != p.placed:
			p.queue_redraw()
			if not p.placed:
				move_child(p, -1)
		p.scale = Vector2.ONE if p.placed else Vector2.ONE * _tray_scale
	_update_status()


## Dica: marca uma peça solta e o lugar dela.
func show_hint() -> void:
	for p in pieces:
		if not p.placed:
			p.hinted = true
			p.queue_redraw()
			slots.hint_cell = grid.pos_to_cell(p.target)
			slots.queue_redraw()
			TweenFx.pop(p, 1.1)
			return


func _clear_hint() -> void:
	slots.hint_cell = Vector2i(-1, -1)
	slots.queue_redraw()
	for p in pieces:
		if p.hinted:
			p.hinted = false
			p.queue_redraw()
