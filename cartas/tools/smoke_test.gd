extends SceneTree
## Teste rápido de tudo. Rodar:
## godot --headless --path . -s res://tools/smoke_test.gd

var fails := 0


func _initialize() -> void:
	_run()


func check(ok: bool, what: String) -> void:
	print(("ok    " if ok else "FALHA ") + what)
	if not ok:
		fails += 1


func wait(sec: float) -> void:
	await create_timer(sec).timeout


func card(id: String) -> CardData:
	return load("res://data/cards/" + id + ".tres")


## Jogo falso para os efeitos de comprar e ganhar energia.
class FakeGame:
	var drawn := 0
	var energy := 0
	func draw_cards(n: int) -> void:
		drawn += n
	func gain_energy(n: int) -> void:
		energy += n


func _run() -> void:
	await process_frame
	_test_data()
	_test_piles()
	await _test_effects()
	await _test_card_view()
	await _test_hand()
	_test_turns()
	await _test_battle()
	await _test_compare()
	await _test_builder()
	print("\n%s (%d falhas)" % ["TUDO OK" if fails == 0 else "COM FALHAS", fails])
	quit(1 if fails > 0 else 0)


func _test_data() -> void:
	var lib: CardLibrary = load("res://data/library.tres")
	check(lib.cards.size() >= 12, "pelo menos 12 cartas (%d)" % lib.cards.size())
	check(card("golpe").text() == "Causa 6 de dano.", "texto sai dos efeitos")
	check(card("curar").text().contains("Removida"), "texto de removida")
	check(card("golpe").needs_target() and not card("defender").needs_target(), "alvo por carta")
	check(SimpleOpponent.intent_for(load("res://data/enemy/garras.tres")).value == "4x2", "intenção de ataque duplo")


func _test_piles() -> void:
	var deck: DeckData = load("res://data/starter_deck.tres")
	var a := DeckPiles.new(deck.cards, 1234)
	var b := DeckPiles.new(deck.cards, 1234)
	var c := DeckPiles.new(deck.cards, 99)
	check(a.draw_pile.cards == b.draw_pile.cards, "mesma semente, mesma ordem")
	check(a.draw_pile.cards != c.draw_pile.cards, "outra semente, outra ordem")
	var reshuffles := [0]
	a.reshuffled.connect(func() -> void: reshuffles[0] += 1)
	for i in 12:
		a.discard_card(a.draw_card())
	check(a.draw_pile.is_empty() and a.discard.count() == 12, "baralho vazio, descarte cheio")
	var x := a.draw_card()
	check(x != null and reshuffles[0] == 1 and a.draw_pile.count() == 11 and a.discard.is_empty(), "descarte volta embaralhado")
	a.exhaust_card(x)
	check(a.total() == 12, "nenhuma carta some (removidas contam)")


func _test_effects() -> void:
	var f := Fighter.new()
	f.max_health = 30
	root.add_child(f)
	var g := FakeGame.new()
	var ctx := EffectContext.new(f, f, g)
	f.add_block(5)
	var d := DamageEffect.new()
	d.amount = 8
	d.apply(ctx)
	check(f.health == 27 and f.block == 0, "escudo absorve o dano")
	var h := HealEffect.new()
	h.amount = 10
	h.apply(ctx)
	check(f.health == 30, "cura não passa do máximo")
	var dr := DrawEffect.new()
	dr.amount = 2
	dr.apply(ctx)
	var en := EnergyEffect.new()
	en.apply(ctx)
	check(g.drawn == 2 and g.energy == 1, "efeitos de comprar e energia")
	# Fila: um de cada vez.
	var q := EffectQueue.new()
	root.add_child(q)
	var order: Array[float] = []
	var t0 := Time.get_ticks_msec()
	q.effect_started.connect(func(_e: EffectData, _c: EffectContext) -> void: order.append((Time.get_ticks_msec() - t0) / 1000.0))
	q.push_card(card("tempestade"), EffectContext.new(f, f, g))
	check(order.size() == 1, "fila começa só com o primeiro efeito")
	await q.emptied
	check(order.size() == 3 and order[2] - order[1] > 0.3, "fila espera a animação de cada efeito")
	check(f.health == 18, "tempestade: 3 x 4 de dano")
	q.queue_free()
	f.queue_free()


func _test_card_view() -> void:
	var cv := (load("res://card/card_view.tscn") as PackedScene).instantiate() as CardView
	cv.data = card("golpe")
	root.add_child(cv)
	await process_frame
	cv.flip(false, 0.1)
	await wait(0.2)
	check(not cv.face_up, "carta virou")
	var long := CardData.new()
	long.description = "Um texto bem comprido para testar se a fonte encolhe até caber dentro da caixa de texto da carta sem cortar nada no final."
	cv.face_up = true
	cv.data = long
	var fl: FitLabel = cv.get_node("Text")
	check(fl.get_theme_font_size("font_size") < fl.max_font_size, "texto longo encolhe (%d)" % fl.get_theme_font_size("font_size"))
	cv.playable = false
	check(cv.modulate.r < 1.0, "carta não jogável escurece")
	cv.queue_free()


func _test_hand() -> void:
	var hand := Hand.new()
	hand.max_cards = 4
	hand.position = Vector2(640, 600)
	root.add_child(hand)
	for i in 5:
		hand.add_card(card("golpe" if i % 2 == 0 else "defender"))
	check(hand.cards.size() == 4, "limite de cartas na mão")
	hand.layout()
	check(is_equal_approx(hand.cards[0].target_position.x, -hand.cards[3].target_position.x), "leque simétrico")
	var x0 := hand.cards[0].target_position.x
	hand.remove_card(hand.cards[3])
	check(hand.cards[0].target_position.x > x0, "leque se reorganiza")
	var area := DropZone.new()
	var target := DropZone.new()
	target.kind = DropZone.Kind.TARGET
	root.add_child(area)
	root.add_child(target)
	hand.zones.assign([area, target])
	check(area.accepts(card("defender")) and not area.accepts(card("golpe")), "área aceita carta sem alvo")
	check(target.accepts(card("golpe")) and not target.accepts(card("defender")), "alvo aceita carta com alvo")
	# Controle: escolhe, pega e confirma.
	var got := []
	hand.play_requested.connect(func(cv: CardView, z: DropZone) -> void: got.append([cv, z]))
	hand._pad = true
	hand._set_hovered(hand.cards[0])
	hand._grab(hand.cards[0])
	check(hand.held != null and target.highlighted, "controle: alvo destacado")
	var ev := InputEventAction.new()
	ev.action = "confirm"
	ev.pressed = true
	hand._unhandled_input(ev)
	check(got.size() == 1 and got[0][1] == target, "controle: jogou no alvo")
	# Não jogável.
	var refused := [0]
	hand.play_refused.connect(func(_cv: CardView) -> void: refused[0] += 1)
	hand.can_play = func(_c: CardData) -> bool: return false
	hand._grab(hand.cards[1])
	check(refused[0] == 1 and hand.held == null, "carta não jogável é recusada")
	hand.queue_free()
	area.queue_free()
	target.queue_free()


func _test_turns() -> void:
	var t := TurnManager.new()
	root.add_child(t)
	var log: Array[String] = []
	t.phase_changed.connect(func(s: TurnManager.Team, p: TurnManager.Phase) -> void: log.append("%d%d" % [s, p]))
	t.start()
	for i in 5:
		t.next_phase()
	check(log == ["00", "01", "02", "10", "11", "12"], "fases e troca de lado")
	check(t.turn == 1, "turno conta quando volta ao primeiro")
	t.next_phase()
	check(t.turn == 2, "turno 2")
	var e := Energy.new()
	root.add_child(e)
	e.refill()
	check(e.spend(2) and not e.spend(2) and e.current == 1, "energia gasta e não fica negativa")
	t.queue_free()
	e.queue_free()


func _test_battle() -> void:
	var b = (load("res://demos/battle/battle.tscn") as PackedScene).instantiate()
	b.use_saved_deck = false
	b.shuffle_seed = 7
	root.add_child(b)
	await wait(1.6)
	check(b.hand.cards.size() == 5 and b.turns.is_player_playing(), "comprou 5 e está jogando")
	check(b.piles.draw_pile.count() == 7, "baralho com 7")
	var atk: CardView = null
	for cv in b.hand.cards:
		if cv.data.id == &"golpe":
			atk = cv
			break
	if atk == null:
		atk = b.hand.add_card(card("golpe"))
	var zone: DropZone = b.enemy.get_child(0)
	var hp: int = b.enemy.health
	b.hand.play_requested.emit(atk, zone)
	await wait(1.4)
	check(b.enemy.health == hp - 6, "golpe tirou 6 do inimigo")
	check(b.energy.current == 2, "gastou 1 de energia")
	check(b.piles.discard.count() == 1, "carta foi para o descarte")
	# Sem energia.
	b.energy.spend(b.energy.current)
	b.hand.update_playable()
	var any_playable := false
	for cv in b.hand.cards:
		any_playable = any_playable or (cv.playable and cv.data.cost > 0)
	check(not any_playable, "sem energia, cartas escurecem")
	# Debug: comprar qualquer carta.
	var n: int = b.hand.cards.size()
	b._on_debug_pick(card("furia"))
	check(b.hand.cards.size() == n + 1, "debug compra qualquer carta")
	# Fim do turno: o inimigo joga sozinho.
	var php: int = b.player.health
	var intent: CardData = b.next_action
	b.end_turn()
	await wait(4.0)
	check(b.turns.turn == 2 and b.turns.is_player_playing(), "voltou para o jogador no turno 2")
	check(b.hand.cards.size() == 5, "mão nova com 5")
	var expected_hit := 0
	for e in intent.effects:
		if e is DamageEffect:
			expected_hit += e.amount
	check(expected_hit == 0 or b.player.health < php, "inimigo fez a ação mostrada (%s)" % intent.display_name)
	check(b.piles.total() + b.hand.cards.size() == 13, "nenhuma carta sumiu (12 + 1 do debug)")
	b.queue_free()
	await process_frame


func _test_compare() -> void:
	var c = (load("res://demos/compare/compare.tscn") as PackedScene).instantiate()
	c.shuffle_seed = 5
	c.think_time = 0.1
	root.add_child(c)
	await process_frame
	check(c.player_pile.count() + c.opp_pile.count() >= 14, "cartas divididas")
	var ok_total := true
	for i in 200:
		await wait(0.1)
		if c.finished:
			break
		if c._player_choosing():
			c.choose(0)
		# Fora da pilha: no máximo as 2 cartas da mesa.
		var total: int = c.player_pile.count() + c.opp_pile.count() + c.tie_pile.count()
		ok_total = ok_total and (total == 16 or total == 14)
	check(c.turns.turn >= 3, "jogou várias rodadas (%d)" % c.turns.turn)
	check(ok_total, "nenhuma carta some")
	c.queue_free()
	await process_frame


func _test_builder() -> void:
	var path := "user://test_deck.cfg"
	var cards: Array[CardData] = [card("golpe"), card("golpe"), card("curar")]
	SavedDeck.save(cards, path)
	var back := SavedDeck.load_cards(path)
	check(back.size() == 3 and back[2] == card("curar"), "baralho salvo e carregado")
	SavedDeck.delete(path)
	var d = (load("res://demos/deck_builder/deck_builder.tscn") as PackedScene).instantiate()
	root.add_child(d)
	await process_frame
	d.deck.clear()
	for i in 4:
		d.add(card("golpe"))
	check(d.add(card("golpe")) != "", "limite de cópias")
	for id in ["defender", "defender", "defender", "defender", "pensar", "pensar", "pensar", "pensar", "curar", "curar", "curar", "curar", "furia", "furia", "furia", "furia"]:
		d.add(card(id))
	check(d.deck.size() == 20 and d.add(card("pocao")) != "", "limite de tamanho")
	check(d.remove(card("furia")) and d.deck.size() == 19, "tirar carta")
	d.queue_free()
	await process_frame
