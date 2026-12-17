extends Node2D
## Demo de batalha: jogador contra um inimigo. Liga a mão, as pilhas,
## os turnos, a energia e a fila de efeitos. Toca os sons e efeitos.

@export var starter_deck: DeckData
@export var enemy_actions: DeckData
@export var library: CardLibrary
## Usa o baralho salvo na demo "Montar baralho", se existir.
@export var use_saved_deck: bool = true
## 0 = embaralha diferente a cada partida.
@export var shuffle_seed: int = 0
@export var hand_size: int = 5
@export var max_energy: int = 3
@export var player_health: int = 60
@export var enemy_health: int = 60
@export_file("*.tscn") var menu_scene: String = "res://menu/main_menu.tscn"

var piles: DeckPiles
var hand: Hand
var player: Fighter
var enemy: Fighter
var energy: Energy
var turns: TurnManager
var queue: EffectQueue
var draw_view: PileView
var discard_view: PileView
var exhaust_view: PileView
var browser: PileBrowser
var rng := RandomNumberGenerator.new()
var next_action: CardData
var finished: bool = false

var _world: Node2D
var _shake: Shake
var _turn_label: Label
var _end_button: Button
var _result: Panel
var _drawing: int = 0
var _playing: int = 0


func _ready() -> void:
	rng.randomize()
	_build()
	var deck: Array[CardData] = []
	if use_saved_deck:
		deck = SavedDeck.load_cards()
	if deck.is_empty():
		deck.assign(starter_deck.cards)
	piles = DeckPiles.new(deck, shuffle_seed)
	piles.reshuffled.connect(_on_reshuffled)
	draw_view.pile = piles.draw_pile
	discard_view.pile = piles.discard
	exhaust_view.pile = piles.exhausted
	_plan_enemy()
	turns.start()


# --- Montagem ---

func _build() -> void:
	_world = Node2D.new()
	add_child(_world)
	var bg := ColorRect.new()
	bg.color = Color(0.13, 0.12, 0.17)
	bg.position = Vector2(-40, -40)
	bg.size = Vector2(1360, 800)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_world.add_child(bg)
	var floor_rect := ColorRect.new()
	floor_rect.color = Color(0.18, 0.15, 0.2)
	floor_rect.position = Vector2(-40, 420)
	floor_rect.size = Vector2(1360, 400)
	floor_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_world.add_child(floor_rect)
	_shake = Shake.new()
	_shake.target = _world
	add_child(_shake)

	player = _fighter("Você", player_health, Color(0.35, 0.55, 0.9), false, Vector2(300, 420))
	enemy = _fighter("Fera da caverna", enemy_health, Color(0.55, 0.3, 0.6), true, Vector2(960, 420))
	player.died.connect(_on_lost)
	enemy.died.connect(_on_won)

	var play_zone := DropZone.new()
	play_zone.kind = DropZone.Kind.AREA
	play_zone.position = Vector2(640, 280)
	play_zone.size = Vector2(1180, 400)
	play_zone.label = "Solte aqui para jogar"
	_world.add_child(play_zone)
	var enemy_zone := DropZone.new()
	enemy_zone.kind = DropZone.Kind.TARGET
	enemy_zone.size = Vector2(240, 260)
	enemy_zone.position = Vector2(0, -110)
	enemy_zone.color = Color(1, 0.4, 0.35)
	enemy.add_child(enemy_zone)

	energy = Energy.new()
	energy.maximum = max_energy
	energy.position = Vector2(90, 500)
	energy.changed.connect(func(_c: int, _m: int) -> void: _refresh_hand())
	add_child(energy)

	draw_view = _pile_view("Baralho", Vector2(90, 640), false, false)
	discard_view = _pile_view("Descarte", Vector2(1190, 640), true, true)
	exhaust_view = _pile_view("Removidas", Vector2(1190, 470), true, true)
	discard_view.clicked.connect(func() -> void: browser.open("Descarte", piles.discard.cards))
	exhaust_view.clicked.connect(func() -> void: browser.open("Removidas do jogo", piles.exhausted.cards))

	hand = Hand.new()
	hand.position = Vector2(640, 628)
	hand.zones.assign([play_zone, enemy_zone])
	hand.can_play = func(c: CardData) -> bool: return energy.can_spend(c.cost)
	hand.play_requested.connect(_on_play_requested)
	hand.play_refused.connect(_on_play_refused)
	hand.hovered_changed.connect(func(cv: CardView) -> void:
		if cv:
			Sfx.play("hover"))
	hand.input_enabled = false
	add_child(hand)

	turns = TurnManager.new()
	turns.phase_changed.connect(_on_phase)
	add_child(turns)
	queue = EffectQueue.new()
	add_child(queue)

	var ui := CanvasLayer.new()
	ui.layer = 10
	add_child(ui)
	_turn_label = _label(ui, "", Vector2(0, 14), Vector2(1280, 30), 22)
	_turn_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var help := _label(ui, "Arraste a carta (ataques: arraste para cima e mire)   Controle: ←/→ escolhe, A joga, B cancela   E/Y: fim do turno   Tab/X: descarte   F1: comprar qualquer carta   Esc: menu", Vector2(10, 48), Vector2(1260, 20), 12)
	help.modulate.a = 0.6
	help.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_end_button = Button.new()
	_end_button.text = "Fim do turno (E)"
	_end_button.position = Vector2(1060, 360)
	_end_button.size = Vector2(170, 44)
	_end_button.focus_mode = Control.FOCUS_NONE
	_end_button.add_theme_font_size_override("font_size", 16)
	_end_button.pressed.connect(end_turn)
	ui.add_child(_end_button)
	_result = Panel.new()
	_result.position = Vector2(440, 220)
	_result.size = Vector2(400, 220)
	_result.visible = false
	ui.add_child(_result)
	browser = PileBrowser.new()
	browser.card_picked.connect(_on_debug_pick)
	add_child(browser)


func _fighter(n: String, hp: int, color: Color, is_enemy: bool, pos: Vector2) -> Fighter:
	var f := Fighter.new()
	f.display_name = n
	f.max_health = hp
	f.body_color = color
	f.is_enemy = is_enemy
	f.position = pos
	f.damaged.connect(_on_damaged.bind(f))
	f.healed.connect(_on_healed.bind(f))
	f.block_changed.connect(_on_block_changed.bind(f))
	_world.add_child(f)
	return f


func _pile_view(title: String, pos: Vector2, face_up: bool, clickable: bool) -> PileView:
	var v := PileView.new()
	v.title = title
	v.face_up = face_up
	v.clickable = clickable
	v.position = pos
	add_child(v)
	return v


func _label(parent: Node, text: String, pos: Vector2, size: Vector2, font_size: int) -> Label:
	var l := Label.new()
	l.text = text
	l.position = pos
	l.size = size
	l.add_theme_font_size_override("font_size", font_size)
	l.add_theme_constant_override("outline_size", 5)
	l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.8))
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(l)
	return l


# --- Turnos ---

func _on_phase(side: TurnManager.Team, phase: TurnManager.Phase) -> void:
	var who := "Seu turno" if side == TurnManager.Team.PLAYER else "Turno do inimigo"
	_turn_label.text = "Turno %d  —  %s: %s" % [turns.turn, who, TurnManager.phase_name(phase)]
	_end_button.disabled = not (side == TurnManager.Team.PLAYER and phase == TurnManager.Phase.PLAY)
	if finished:
		return
	if side == TurnManager.Team.PLAYER:
		match phase:
			TurnManager.Phase.DRAW:
				player.reset_block()
				energy.refill()
				await draw_cards(hand_size)
				await _wait(0.1)
				turns.next_phase()
			TurnManager.Phase.PLAY:
				_set_hand_enabled(true)
			TurnManager.Phase.END:
				_set_hand_enabled(false)
				await _discard_hand()
				await _wait(0.3)
				turns.next_phase()
	else:
		match phase:
			TurnManager.Phase.DRAW:
				enemy.reset_block()
				await _wait(0.4)
				turns.next_phase()
			TurnManager.Phase.PLAY:
				# O inimigo joga sozinho a ação mostrada.
				await _wait(0.3)
				if next_action:
					FloatingText.spawn(_world, enemy.center() + Vector2(0, -120), next_action.display_name, Color(1, 0.9, 0.6), 22)
					queue.push_card(next_action, EffectContext.new(enemy, player, self))
					await _wait_queue()
				await _wait(0.3)
				turns.next_phase()
			TurnManager.Phase.END:
				_plan_enemy()
				turns.next_phase()


func end_turn() -> void:
	if turns.is_player_playing() and _playing == 0 and _drawing == 0 and not hand.held:
		turns.end_turn()


func _plan_enemy() -> void:
	next_action = SimpleOpponent.pick_action(enemy_actions.cards, next_action, rng)
	enemy.intent = SimpleOpponent.intent_for(next_action)


# --- Cartas ---

## Compra n cartas (uma de cada vez, voando do baralho).
func draw_cards(n: int) -> void:
	_drawing += 1
	for i in n:
		if hand.is_full():
			FloatingText.spawn(self, hand.global_position + Vector2(0, -150), "Mão cheia!", Color(1, 0.6, 0.4), 22)
			break
		var c := piles.draw_card()
		if not c:
			FloatingText.spawn(self, draw_view.global_position + Vector2(0, -80), "Sem cartas", Color(1, 0.6, 0.4), 18)
			break
		hand.add_card(c, draw_view.global_position)
		Sfx.play("draw")
		await _wait(0.12)
	_drawing -= 1
	_refresh_hand()


## Chamado pelos efeitos.
func gain_energy(n: int) -> void:
	energy.gain(n)
	FloatingText.spawn(self, energy.global_position + Vector2(0, -40), "+%d energia" % n, Color(0.5, 0.85, 1), 20)


func _on_play_requested(cv: CardView, zone: DropZone) -> void:
	if not turns.is_player_playing() or not energy.spend(cv.data.cost):
		_on_play_refused(cv)
		return
	hand.remove_card(cv)
	_playing += 1
	_set_hand_enabled(false)
	Sfx.play("play")
	var target: Fighter = zone.get_parent() as Fighter if zone.kind == DropZone.Kind.TARGET else null
	# A carta vai para o meio, os efeitos rodam e ela vai para o descarte.
	cv.z_index = 150
	cv.target_position = hand.to_local(Vector2(640, 300))
	cv.target_rotation = 0.0
	cv.target_scale = Vector2.ONE * 1.15
	await _wait(0.2)
	queue.push_card(cv.data, EffectContext.new(player, target, self))
	await _wait_queue()
	if cv.data.exhaust:
		await _burn(cv)
		piles.exhaust_card(cv.data)
	else:
		await _fly_to(cv, discard_view)
		piles.discard_card(cv.data)
	_playing -= 1
	if not finished and turns.is_player_playing() and _playing == 0:
		_set_hand_enabled(true)


func _on_play_refused(cv: CardView) -> void:
	Sfx.play("error")
	var msg := "Sem energia" if not energy.can_spend(cv.data.cost) else "Agora não"
	FloatingText.spawn(self, cv.global_position + Vector2(0, -110), msg, Color(1, 0.5, 0.4), 20)


func _discard_hand() -> void:
	for cv in hand.cards.duplicate():
		hand.remove_card(cv)
		_fly_to(cv, discard_view).connect(func() -> void: piles.discard_card(cv.data))
		await _wait(0.06)
	await _wait(0.35)


## A carta voa até a pilha e some. Devolve um sinal para quem quiser esperar.
func _fly_to(cv: CardView, view: PileView) -> Signal:
	cv.follow = false
	cv.z_index = 120
	var tw := cv.create_tween()
	tw.tween_property(cv, "global_position", view.global_position, 0.35).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	tw.parallel().tween_property(cv, "target_scale", Vector2.ONE * view.card_scale, 0.35)
	tw.parallel().tween_property(cv, "target_rotation", 0.6, 0.35)
	tw.tween_callback(cv.queue_free)
	return tw.finished


## Carta removida do jogo: some queimando e aparece na pilha de removidas.
func _burn(cv: CardView) -> void:
	var tw := cv.create_tween()
	tw.tween_property(cv, "modulate", Color(1, 0.5, 0.2, 0), 0.4)
	tw.parallel().tween_property(cv, "target_scale", Vector2.ONE * 1.4, 0.4)
	await tw.finished
	cv.queue_free()


func _on_reshuffled() -> void:
	Sfx.play("shuffle")
	FloatingText.spawn(self, draw_view.global_position + Vector2(0, -90), "Embaralhado!", Color(1, 0.9, 0.5), 20)
	# Algumas cartas voam do descarte para o baralho.
	for i in mini(piles.draw_pile.count(), 6):
		var cv := hand.card_scene.instantiate() as CardView
		cv.face_up = false
		add_child(cv)
		cv.follow = false
		cv.snap(discard_view.global_position + Vector2(-i * 2, 0), 0.0, Vector2.ONE * 0.55)
		var tw := cv.create_tween()
		tw.tween_interval(i * 0.04)
		tw.tween_property(cv, "global_position", draw_view.global_position, 0.35).set_trans(Tween.TRANS_SINE)
		tw.tween_callback(cv.queue_free)


func _set_hand_enabled(on: bool) -> void:
	hand.input_enabled = on and not finished
	_refresh_hand()


func _refresh_hand() -> void:
	if hand:
		hand.update_playable()


# --- Efeitos visuais ---

func _on_damaged(amount: int, blocked: int, f: Fighter) -> void:
	if amount > 0:
		FloatingText.spawn(_world, f.center(), "-%d" % amount, Color(1, 0.35, 0.3), 34)
		_shake.shake(clampf(0.3 + amount / 20.0, 0.3, 1.0))
		Sfx.play("hit")
	if blocked > 0:
		FloatingText.spawn(_world, f.center() + Vector2(0, 30), "Bloqueou %d" % blocked, Color(0.5, 0.75, 1), 20)
		if amount == 0:
			Sfx.play("block", 0.8)


func _on_healed(amount: int, f: Fighter) -> void:
	FloatingText.spawn(_world, f.center(), "+%d" % amount, Color(0.4, 1, 0.5), 30)
	Sfx.play("heal")


var _last_block := {}

func _on_block_changed(block: int, f: Fighter) -> void:
	var before: int = _last_block.get(f, 0)
	_last_block[f] = block
	if block > before:
		FloatingText.spawn(_world, f.center() + Vector2(0, 20), "+%d escudo" % (block - before), Color(0.5, 0.75, 1), 22)
		Sfx.play("block")


# --- Fim ---

func _on_won() -> void:
	_finish("Vitória!", "A fera foi derrotada.")
	Sfx.play("win")


func _on_lost() -> void:
	_finish("Derrota", "Você caiu. Tente outro baralho.")
	Sfx.play("lose")


func _finish(title: String, sub: String) -> void:
	finished = true
	turns.stop()
	queue.clear()
	_set_hand_enabled(false)
	_end_button.disabled = true
	await _wait(0.6)
	_result.visible = true
	var t := _label(_result, title, Vector2(0, 30), Vector2(400, 40), 34)
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var s := _label(_result, sub, Vector2(0, 80), Vector2(400, 24), 16)
	s.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var again := Button.new()
	again.text = "Jogar de novo"
	again.position = Vector2(40, 150)
	again.size = Vector2(150, 40)
	again.pressed.connect(func() -> void: get_tree().reload_current_scene())
	_result.add_child(again)
	var menu := Button.new()
	menu.text = "Menu"
	menu.position = Vector2(210, 150)
	menu.size = Vector2(150, 40)
	menu.pressed.connect(_go_menu)
	_result.add_child(menu)
	again.grab_focus()


func _go_menu() -> void:
	if menu_scene != "":
		get_tree().change_scene_to_file(menu_scene)


# --- Entrada ---

func _unhandled_input(event: InputEvent) -> void:
	if browser.visible:
		return
	if event.is_action_pressed("end_turn"):
		end_turn()
	elif event.is_action_pressed("view_discard"):
		browser.open("Descarte", piles.discard.cards)
	elif event.is_action_pressed("debug_draw"):
		browser.open("Debug: escolha uma carta para comprar", library.cards, true)
	elif event.is_action_pressed("cancel") and not hand.held:
		_go_menu()


func _on_debug_pick(c: CardData) -> void:
	if hand.add_card(c, draw_view.global_position):
		Sfx.play("draw")
		_refresh_hand()


# --- Ajudantes ---

func _wait(sec: float) -> void:
	await get_tree().create_timer(sec).timeout


func _wait_queue() -> void:
	if queue.is_busy():
		await queue.emptied
