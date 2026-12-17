extends PuzzleBase
## Sequência (estilo Genius): repita a sequência de botões. A cada rodada
## ela cresce um passo e fica mais rápida. Errar repete a mesma sequência.


class Pad:
	extends Node2D
	var color: Color
	var size: Vector2
	var lit: float = 0.0:
		set(value):
			lit = value
			queue_redraw()

	func _draw() -> void:
		var r := Rect2(-size / 2.0, size)
		draw_rect(r.grow(2), Color(0, 0, 0, 0.6))
		draw_rect(r, color.darkened(0.45).lerp(color.lightened(0.35), lit))
		draw_rect(r.grow(-4), color.darkened(0.2).lerp(Color.WHITE, lit * 0.6), false, 2.0)


var grid: Grid
var cursor: GridCursor
var pads: Array[Pad] = []
var sequence: Array[int] = []
var mistakes: int = 0
var _round: int = 0
var _input_index: int = 0
var _player_turn: bool = false
var _token: int = 0


func _setup() -> void:
	var lvl := level as SequenceLevel
	var n := lvl.colors.size()
	var rows := ceili(float(n) / lvl.columns)
	grid = Grid.fit(Vector2i(lvl.columns, rows), area.grow(-20), 90.0)
	pads.clear()
	for i in n:
		var p := Pad.new()
		p.color = lvl.colors[i]
		p.size = grid.cell_size - Vector2(10, 10)
		p.position = grid.cell_to_pos(grid.cell_of(i))
		add_child(p)
		pads.append(p)
	cursor = GridCursor.new()
	cursor.grid = grid
	cursor.activated.connect(_on_activated)
	add_child(cursor)
	sequence.clear()
	mistakes = 0
	_round = 0
	_next_round()


func _interval() -> float:
	var lvl := level as SequenceLevel
	return maxf(lvl.min_interval, lvl.start_interval - lvl.speed_up * (_round - 1))


func _update_status() -> void:
	var lvl := level as SequenceLevel
	var turn := "Sua vez" if _player_turn else "Observe..."
	status_changed.emit("Rodada %d/%d   Erros: %d   %s" % [_round, lvl.rounds, mistakes, turn])


func _next_round() -> void:
	_round += 1
	sequence.append(randi() % pads.size())
	_play_sequence(0.8)


## Mostra a sequência; o jogador só joga depois.
func _play_sequence(delay: float) -> void:
	_player_turn = false
	_input_index = 0
	busy = true
	_token += 1
	var mine := _token
	_update_status()
	await get_tree().create_timer(delay).timeout
	for i in sequence:
		if mine != _token or not is_inside_tree():
			return
		_light(i, _interval() * 0.7)
		await get_tree().create_timer(_interval()).timeout
	if mine != _token:
		return
	busy = false
	_player_turn = true
	_update_status()


func _light(i: int, time: float) -> void:
	var p := pads[i]
	sound("tone", (level as SequenceLevel).notes[i % (level as SequenceLevel).notes.size()])
	p.lit = 1.0
	var tw := p.create_tween()
	tw.tween_property(p, "scale", Vector2.ONE * 1.06, 0.05)
	tw.tween_interval(time * 0.6)
	tw.tween_property(p, "lit", 0.0, time * 0.4)
	tw.parallel().tween_property(p, "scale", Vector2.ONE, time * 0.4)


func _on_activated(cell: Vector2i) -> void:
	var i := grid.index(cell)
	if finished or i >= pads.size():
		return
	if busy or not _player_turn:
		TweenFx.shake(pads[i], 2.0)
		return
	_light(i, 0.3)
	add_move()
	if sequence[_input_index] != i:
		mistakes += 1
		sound("wrong")
		for p in pads:
			TweenFx.shake(p, 4.0)
		_play_sequence(1.0)
		return
	_input_index += 1
	if _input_index == sequence.size():
		_player_turn = false
		busy = true
		if _round >= (level as SequenceLevel).rounds:
			_update_status()
			await get_tree().create_timer(0.4).timeout
			win()
		else:
			sound("correct")
			_next_round()


## Estrelas pelos erros: nenhum = 3, um = 2.
func score_stars(_time: float) -> int:
	return 3 if mistakes == 0 else (2 if mistakes == 1 else 1)


func goal_text() -> String:
	return "3★: sem errar"


## Dica: mostra a sequência de novo (recomeça a resposta).
func show_hint() -> void:
	if _player_turn:
		_play_sequence(0.3)
