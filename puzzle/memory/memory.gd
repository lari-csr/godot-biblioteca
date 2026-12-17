extends PuzzleBase
## Memória: vire duas cartas; se forem iguais, ficam abertas.
## O tamanho da grade e as cartas vêm de MemoryLevel.

## Tempo para virar uma carta (s).
@export var flip_time: float = 0.18
## Quanto tempo o par errado fica à mostra (s).
@export var miss_delay: float = 0.7


class Card:
	extends Node2D
	var data: CardData
	var size: Vector2
	var face_up: bool = false
	var matched: bool = false
	var glow: float = 0.0

	func _draw() -> void:
		var r := Rect2(-size / 2.0, size)
		draw_rect(r.grow(1), Color(0, 0, 0, 0.5))
		if not face_up:
			draw_rect(r, Color(0.25, 0.35, 0.7))
			draw_rect(r.grow(-3), Color(0.32, 0.45, 0.85), false, 1.5)
			draw_circle(Vector2.ZERO, size.x * 0.12, Color(0.45, 0.6, 1))
			return
		draw_rect(r, Color(0.95, 0.94, 0.9) if not matched else Color(0.85, 1, 0.88))
		var rad := minf(size.x, size.y) * 0.32
		var pts := PackedVector2Array()
		var n := data.sides if data.sides >= 3 else 20
		for i in n:
			var a := deg_to_rad(data.rotation_degrees) - PI / 2.0 + TAU * i / n
			pts.append(Vector2(cos(a), sin(a)) * rad)
		draw_colored_polygon(pts, data.color)
		if data.ring:
			draw_circle(Vector2.ZERO, rad * 0.42, Color(0.95, 0.94, 0.9))
		if glow > 0.0:
			draw_rect(r, Color(1, 0.9, 0.4, glow), false, 3.0)


var grid: Grid
var cursor: GridCursor
var cards: Array[Card] = []
var _open: Array[Card] = []
var _pairs: int = 0


func _setup() -> void:
	var lvl := level as MemoryLevel
	grid = Grid.fit(Vector2i(lvl.columns, lvl.rows), area, 64.0)
	var pair_count := lvl.columns * lvl.rows / 2
	var deck: Array[CardData] = []
	for i in pair_count:
		var d := lvl.cards[i % lvl.cards.size()]
		deck.append(d)
		deck.append(d)
	deck.shuffle()
	cards.clear()
	_open.clear()
	_pairs = 0
	for i in deck.size():
		var c := Card.new()
		c.data = deck[i]
		c.size = grid.cell_size - Vector2(6, 6)
		c.position = grid.cell_to_pos(grid.cell_of(i))
		add_child(c)
		cards.append(c)
	cursor = GridCursor.new()
	cursor.grid = grid
	cursor.activated.connect(_on_activated)
	add_child(cursor)
	_update_status()
	if lvl.peek_time > 0.0:
		_peek_all(lvl.peek_time)


func _update_status() -> void:
	status_changed.emit("Pares: %d/%d" % [_pairs, cards.size() / 2])


func _on_activated(cell: Vector2i) -> void:
	if finished:
		return
	var i := grid.index(cell)
	if i >= cards.size():
		return
	var c := cards[i]
	if busy or c.face_up or _open.size() >= 2:
		TweenFx.shake(c)
		sound("wrong")
		return
	_flip(c, true)
	sound("flip")
	_open.append(c)
	if _open.size() == 2:
		add_move()
		_check_pair()


func _check_pair() -> void:
	var a := _open[0]
	var b := _open[1]
	busy = true
	await get_tree().create_timer(flip_time * 2.0).timeout
	if a.data == b.data:
		a.matched = true
		b.matched = true
		a.queue_redraw()
		b.queue_redraw()
		TweenFx.pop(a, 1.12)
		TweenFx.pop(b, 1.12)
		sound("correct")
		_pairs += 1
		_open.clear()
		busy = false
		_update_status()
		if _pairs * 2 == cards.size():
			await get_tree().create_timer(0.3).timeout
			win()
		return
	await get_tree().create_timer(miss_delay).timeout
	sound("wrong")
	TweenFx.shake(a)
	TweenFx.shake(b)
	_flip(a, false)
	_flip(b, false)
	_open.clear()
	busy = false


## Animação de virar: encolhe na horizontal, troca o lado e volta.
func _flip(c: Card, up: bool) -> void:
	var tw := c.create_tween()
	tw.tween_property(c, "scale:x", 0.0, flip_time / 2.0).set_ease(Tween.EASE_IN)
	tw.tween_callback(func() -> void:
		c.face_up = up
		c.queue_redraw())
	tw.tween_property(c, "scale:x", 1.0, flip_time / 2.0).set_ease(Tween.EASE_OUT)


func _peek_all(time: float) -> void:
	busy = true
	for c in cards:
		_flip(c, true)
	await get_tree().create_timer(time).timeout
	for c in cards:
		if not c.matched and not c in _open:
			_flip(c, false)
	busy = false


## Dica: mostra um par por um instante.
func show_hint() -> void:
	if busy:
		return
	for a in cards:
		if a.matched or a.face_up:
			continue
		for b in cards:
			if b != a and b.data == a.data and not b.matched:
				_flash(a)
				_flash(b)
				return


func _flash(c: Card) -> void:
	var was_up := c.face_up
	_flip(c, true)
	c.glow = 1.0
	await get_tree().create_timer(0.8).timeout
	c.glow = 0.0
	if not was_up and not c.matched and not c in _open:
		_flip(c, false)
	c.queue_redraw()
