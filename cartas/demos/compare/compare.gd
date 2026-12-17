extends Node2D
## Demo de comparar atributos: cada um vira a carta de cima, quem escolhe
## diz o atributo, o maior vence e leva as duas. Quem ficar com tudo ganha.
## A vez de escolher alterna entre jogador e oponente.

@export var card_set: DeckData
## 0 = embaralha diferente a cada partida.
@export var shuffle_seed: int = 0
## Limite de rodadas: depois disso vence quem tem mais cartas.
@export var max_rounds: int = 40
## Tempo que o oponente "pensa".
@export var think_time: float = 1.0
@export var card_scene: PackedScene = preload("res://card/card_view.tscn")
@export_file("*.tscn") var menu_scene: String = "res://menu/main_menu.tscn"

const CARD_SCALE := 1.7
const PLAYER_SLOT := Vector2(430, 360)
const OPP_SLOT := Vector2(850, 360)

var player_pile := CardPile.new()
var opp_pile := CardPile.new()
var tie_pile := CardPile.new()
var turns: TurnManager
var player_card: CardView
var opp_card: CardView
var chosen: int = -1
var finished: bool = false
var rng := RandomNumberGenerator.new()

var _averages: Dictionary = {}
var _player_view: PileView
var _opp_view: PileView
var _tie_view: PileView
var _info: Label
var _result: Label
var _end_panel: Panel
var _focus_stat: int = 0


func _ready() -> void:
	_build()
	if shuffle_seed != 0:
		rng.seed = shuffle_seed
	else:
		rng.randomize()
	# Média de cada atributo (o oponente usa para escolher).
	for c in card_set.cards:
		for k in c.stats:
			_averages[k] = _averages.get(k, 0.0) + float(c.stats[k]) / card_set.cards.size()
	var all := CardPile.new()
	for c in card_set.cards:
		all.cards.append(c)
	all.shuffle(rng)
	Sfx.play("shuffle")
	for i in all.count():
		(player_pile if i % 2 == 0 else opp_pile).cards.append(all.cards[i])
	player_pile.changed.emit()
	opp_pile.changed.emit()
	turns.start()


func _build() -> void:
	var bg := ColorRect.new()
	bg.color = Color(0.12, 0.16, 0.14)
	bg.size = Vector2(1280, 720)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bg)
	_player_view = _pile("Suas cartas", Vector2(130, 560), player_pile)
	_opp_view = _pile("Oponente", Vector2(1150, 160), opp_pile)
	_tie_view = _pile("Empate", Vector2(640, 620), tie_pile)
	turns = TurnManager.new()
	turns.phase_changed.connect(_on_phase)
	add_child(turns)
	var ui := CanvasLayer.new()
	add_child(ui)
	_info = _label(ui, "", Vector2(0, 30), 24)
	_result = _label(ui, "", Vector2(0, 80), 20)
	var help := _label(ui, "Clique num atributo da sua carta   Controle/teclado: ↑/↓ escolhe, Enter/A confirma   Esc: menu", Vector2(0, 690), 12)
	help.modulate.a = 0.6
	_end_panel = Panel.new()
	_end_panel.position = Vector2(440, 230)
	_end_panel.size = Vector2(400, 200)
	_end_panel.visible = false
	ui.add_child(_end_panel)


func _pile(title: String, pos: Vector2, pile: CardPile) -> PileView:
	var v := PileView.new()
	v.title = title
	v.position = pos
	v.pile = pile
	add_child(v)
	return v


func _label(parent: Node, text: String, pos: Vector2, font_size: int) -> Label:
	var l := Label.new()
	l.text = text
	l.position = pos
	l.size = Vector2(1280, 30)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", font_size)
	l.add_theme_constant_override("outline_size", 5)
	l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.8))
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(l)
	return l


# --- Rodada ---

func _on_phase(side: TurnManager.Team, phase: TurnManager.Phase) -> void:
	if finished:
		return
	match phase:
		TurnManager.Phase.DRAW:
			if player_pile.is_empty() or opp_pile.is_empty() or turns.turn > max_rounds:
				_game_over()
				return
			_result.text = ""
			await _reveal()
			turns.next_phase()
		TurnManager.Phase.PLAY:
			if side == TurnManager.Team.PLAYER:
				_info.text = "Rodada %d — escolha um atributo" % turns.turn
				_focus_stat = 0
				player_card.hover_stat = 0
			else:
				_info.text = "Rodada %d — o oponente está escolhendo..." % turns.turn
				await get_tree().create_timer(think_time).timeout
				var key := SimpleOpponent.pick_stat(opp_card.data, _averages)
				choose(opp_card.data.stats.keys().find(key))
		TurnManager.Phase.END:
			await _compare()
			turns.next_phase()


## Cada um tira a carta de cima. A do oponente fica virada.
func _reveal() -> void:
	chosen = -1
	player_card = _spawn(player_pile.draw(), _player_view.global_position, PLAYER_SLOT, true)
	opp_card = _spawn(opp_pile.draw(), _opp_view.global_position, OPP_SLOT, false)
	Sfx.play("draw")
	await get_tree().create_timer(0.45).timeout


func _spawn(data: CardData, from: Vector2, to: Vector2, flip_up: bool) -> CardView:
	var cv := card_scene.instantiate() as CardView
	cv.data = data
	cv.face_up = false
	add_child(cv)
	cv.snap(from, 0.0, Vector2.ONE * 0.55)
	cv.target_position = to
	cv.target_scale = Vector2.ONE * CARD_SCALE
	if flip_up:
		cv.flip(true, 0.35)
	return cv


## Escolhe o atributo i (o jogador pelo clique, o oponente sozinho).
func choose(i: int) -> void:
	if chosen >= 0 or i < 0 or turns.phase != TurnManager.Phase.PLAY:
		return
	chosen = i
	player_card.hover_stat = -1
	player_card.selected_stat = i
	opp_card.selected_stat = i
	Sfx.play("select")
	turns.next_phase()


func _compare() -> void:
	_info.text = "Rodada %d — comparando" % turns.turn
	opp_card.flip(true, 0.35)
	Sfx.play("flip")
	await get_tree().create_timer(0.6).timeout
	var key: String = player_card.data.stats.keys()[chosen]
	var a: int = player_card.data.stats[key]
	var b: int = opp_card.data.stats[opp_card.data.stats.keys()[chosen]]
	var winner: CardPile = null
	var msg := "%s: %d x %d — " % [key, a, b]
	if a > b:
		winner = player_pile
		msg += "você venceu a rodada!"
		Sfx.play("heal")
		_pop(player_card)
	elif b > a:
		winner = opp_pile
		msg += "o oponente venceu a rodada."
		Sfx.play("hit")
		_pop(opp_card)
	else:
		msg += "empate! As cartas vão para o monte do empate."
		Sfx.play("block")
	_result.text = msg
	await get_tree().create_timer(1.2).timeout
	# Cartas voam para o monte de quem venceu (por baixo).
	var to_view := _tie_view
	if winner == player_pile:
		to_view = _player_view
	elif winner == opp_pile:
		to_view = _opp_view
	var mine := player_card.data
	var theirs := opp_card.data
	for cv in [player_card, opp_card]:
		_fly(cv, to_view)
	await get_tree().create_timer(0.45).timeout
	if winner:
		winner.add_bottom(mine)
		winner.add_bottom(theirs)
		while not tie_pile.is_empty():
			winner.add_bottom(tie_pile.draw())
	else:
		tie_pile.add(mine)
		tie_pile.add(theirs)


func _pop(cv: CardView) -> void:
	cv.target_scale = Vector2.ONE * CARD_SCALE * 1.1
	cv.glow = true


func _fly(cv: CardView, view: PileView) -> void:
	cv.glow = false
	cv.follow = false
	var tw := cv.create_tween()
	tw.tween_property(cv, "global_position", view.global_position, 0.4).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	tw.parallel().tween_property(cv, "target_scale", Vector2.ONE * 0.55, 0.4)
	tw.tween_callback(cv.queue_free)


func _game_over() -> void:
	finished = true
	turns.stop()
	var p := player_pile.count()
	var o := opp_pile.count()
	var won := p > o
	_info.text = ""
	_end_panel.visible = true
	var t := Label.new()
	t.text = ("Você venceu!" if won else ("Empate!" if p == o else "O oponente venceu."))
	t.position = Vector2(0, 30)
	t.size = Vector2(400, 40)
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	t.add_theme_font_size_override("font_size", 30)
	_end_panel.add_child(t)
	var s := Label.new()
	s.text = "Cartas: você %d, oponente %d" % [p, o]
	s.position = Vector2(0, 80)
	s.size = Vector2(400, 24)
	s.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_end_panel.add_child(s)
	var again := Button.new()
	again.text = "Jogar de novo"
	again.position = Vector2(40, 130)
	again.size = Vector2(150, 40)
	again.pressed.connect(func() -> void: get_tree().reload_current_scene())
	_end_panel.add_child(again)
	var menu := Button.new()
	menu.text = "Menu"
	menu.position = Vector2(210, 130)
	menu.size = Vector2(150, 40)
	menu.pressed.connect(func() -> void: get_tree().change_scene_to_file(menu_scene))
	_end_panel.add_child(menu)
	again.grab_focus()
	Sfx.play("win" if won else "lose")


# --- Entrada ---

func _player_choosing() -> bool:
	return not finished and turns.side == TurnManager.Team.PLAYER and turns.phase == TurnManager.Phase.PLAY and chosen < 0


func _process(_delta: float) -> void:
	if _player_choosing() and player_card:
		var i := player_card.stat_at(get_global_mouse_position())
		if i >= 0:
			_focus_stat = i
		player_card.hover_stat = _focus_stat


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("cancel"):
		get_tree().change_scene_to_file(menu_scene)
		return
	if not _player_choosing() or not player_card:
		return
	var n := player_card.data.stats.size()
	if event.is_action_pressed("nav_up"):
		_focus_stat = posmod(_focus_stat - 1, n)
		Sfx.play("hover")
	elif event.is_action_pressed("nav_down"):
		_focus_stat = posmod(_focus_stat + 1, n)
		Sfx.play("hover")
	elif event.is_action_pressed("confirm"):
		choose(_focus_stat)
	var mb := event as InputEventMouseButton
	if mb and mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
		choose(player_card.stat_at(mb.position))
