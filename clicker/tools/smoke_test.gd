extends SceneTree
# Testa a lógica sem abrir janela.
# godot --headless --path . -s res://tools/smoke_test.gd

var fails: int = 0


func ok(cond: bool, what: String) -> void:
	print(("ok    " if cond else "FALHA ") + what)
	if not cond:
		fails += 1


func near(a: Big, b: float, what: String) -> void:
	var good := absf(a.to_float() - b) <= absf(b) * 1e-6 + 1e-9
	ok(good, "%s (%s ≈ %s)" % [what, a, b])


func _initialize() -> void:
	_numbers()
	_costs()
	await _economy()
	print("\nTUDO OK (0 falhas)" if fails == 0 else "\n%d FALHA(S)" % fails)
	quit(1 if fails > 0 else 0)


func _numbers() -> void:
	ok(NumberFormat.big(Big.of(1500)) == "1,5 mil", "1500 = 1,5 mil")
	ok(NumberFormat.big(Big.of(2.34e6)) == "2,3 mi", "2,34e6 = 2,3 mi")
	ok(NumberFormat.big(Big.of(4.1e9)) == "4,1 bi", "4,1e9 = 4,1 bi")
	ok(NumberFormat.big(Big.of(999999)) == "999,9 mil", "arredonda para baixo")
	ok(NumberFormat.big(Big.of(0.25), 1) == "0,2", "decimal com vírgula")
	var huge := Big.pow10(1000).mul_f(5)
	ok(NumberFormat.big(huge) == "5,00e1000", "1e1000 não estoura")
	ok(huge.add(huge).gt(huge), "soma de enormes")
	ok(Big.parse(huge.to_save()).cmp(huge) == 0, "salvar/ler Big")
	near(Big.of(10).sub(Big.of(3)), 7.0, "10 − 3")
	near(Big.of(1e12).pow_f(0.5), 1e6, "raiz de 1e12")
	NumberFormat.notation = NumberFormat.Notation.SCIENTIFIC
	ok(NumberFormat.big(Big.of(4.1e9)) == "4,10e9", "notação científica")
	NumberFormat.notation = NumberFormat.Notation.NAMES


func _costs() -> void:
	var g := GeneratorData.new()
	g.base_cost = 10
	g.cost_growth = 1.15
	near(g.cost(0, 1), 10.0, "preço da 1ª")
	near(g.cost(1, 1), 11.5, "preço da 2ª")
	var sum := 0.0
	for k in 10:
		sum += 10.0 * pow(1.15, k)
	near(g.cost(0, 10), sum, "preço de 10 = soma")
	ok(g.max_affordable(0, Big.of(sum)) == 10, "máx com dinheiro exato = 10")
	ok(g.max_affordable(0, Big.of(sum - 0.01)) == 9, "máx com 1 centavo a menos = 9")
	ok(g.max_affordable(0, Big.of(9)) == 0, "máx sem dinheiro = 0")
	ok(g.cost(3000, 1).e > 180, "preço com 3000 unidades não estoura")
	ok(g.max_affordable(0, Big.pow10(60)) > 900, "máx com dinheiro enorme")


func _economy() -> void:
	var cfg: EconomyConfig = load("res://data/config.tres")
	var e := Economy.new()
	e.config = cfg
	e.running = false
	root.add_child(e)
	await process_frame
	var pic: GeneratorData = cfg.generators[0]
	e.click()
	near(e.points, 1.0, "clique dá 1")
	ok(not e.buy(pic, 1), "não compra sem dinheiro")
	e.earn(Big.of(100))
	ok(e.buy(pic, 1), "compra picareta")
	near(e.pps(), 0.2, "produção 0,2/s")
	near(e.points, 91.0, "pagou 10")
	ok(e.available_upgrades().is_empty(), "nenhuma melhoria antes do marco")
	for i in 9:
		e.click()
	var avail := e.available_upgrades()
	ok(avail.size() == 1 and avail[0].id == &"luvas", "10 cliques liberam Luvas")
	ok(e.buy_upgrade(avail[0]), "compra Luvas")
	near(e.click_value(), 2.0, "clique ×2")
	e.earn(Big.of(1e4))
	var n := e.max_buy(pic)
	ok(n > 10 and e.buy(pic, n), "compra o máximo (%d)" % n)
	var before := e.pps()
	var tier: UpgradeData
	for u in e.available_upgrades():
		if u.id == &"picareta_ii":
			tier = u
	ok(tier != null, "10 picaretas liberam Picareta II")
	e.earn(Big.of(1e4))
	e.buy_upgrade(tier)
	near(e.pps(), before.to_float() * 2.0, "Picareta II dobra a produção")
	# bônus temporário
	var base := e.pps()
	e.add_buff(&"frenesi", "Frenesi", 7.0, 1.0, 5.0)
	near(e.pps(), base.to_float() * 7.0, "frenesi ×7")
	e.running = true
	for i in 12:
		e._process(0.5)
	e.running = false
	near(e.pps(), base.to_float(), "frenesi acaba")
	# offline
	near(e.offline_gain(3600), base.to_float() * 3600 * 0.5, "offline 1h = metade")
	near(e.offline_gain(1e6), base.to_float() * 8 * 3600 * 0.5, "offline limitado a 8h")
	# combo
	var combo := ComboCounter.new()
	root.add_child(combo)
	var m := 1.0
	for i in 10:
		m = combo.register()
	ok(is_equal_approx(m, 1.24), "combo 10 = ×1,24")
	combo._process(1.0)
	ok(combo.count == 0, "combo zera parado")
	# conquistas
	var tr := AchievementTracker.new()
	tr.economy = e
	tr.achievements.append(load("res://data/achievements/clique1.tres"))
	tr.achievements.append(load("res://data/achievements/ganho1t.tres"))
	root.add_child(tr)
	var got: Array = []
	tr.unlocked.connect(func(a: AchievementData) -> void: got.append(a.id))
	tr.check()
	ok(got == [&"clique1"], "libera só a conquista atingida")
	ok(e.achievement_mult() > 1.0, "conquista dá bônus")
	# salvar e carregar
	var save := SaveSystem.new()
	save.economy = e
	save.load_on_ready = false
	save.path = "user://_teste_save.json"
	root.add_child(save)
	save.save_game()
	var pts := e.points
	var owned := e.count(pic)
	e.hard_reset()
	ok(e.points.is_zero() and e.count(pic) == 0, "apagar tudo")
	var away: Array = []
	save.offline_returned.connect(func(s: float, g: Big) -> void: away.append(g))
	ok(save.load_game(), "carrega save")
	ok(e.points.cmp(pts) == 0 and e.count(pic) == owned, "save volta igual")
	ok(away.is_empty(), "sem tela offline se acabou de salvar")
	var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(save.path))
	d["saved_at"] = float(d["saved_at"]) - 7200.0
	FileAccess.open(save.path, FileAccess.WRITE).store_string(JSON.stringify(d))
	save.load_game()
	ok(away.size() == 1, "2h fora mostra a tela offline")
	save.delete_save()
	# prestígio
	ok(not e.can_prestige(), "sem prestígio antes de 1 mi")
	e.earn(Big.of(1e8))
	near(e.prestige_gain(), 10.0, "1e8 ganhos = 10 de prestígio")
	near(e.next_prestige_at(), 1.21e8, "próximo ponto em 1,21e8")
	ok(e.do_prestige(), "recomeça")
	ok(e.points.is_zero() and e.count(pic) == 0 and e.bought.is_empty(), "rodada zerada")
	near(e.prestige_mult(), 2.0, "10 pontos = ×2")
	ok(not e.achievements.is_empty(), "conquistas ficam")
	e.click()
	near(e.points, 2.0 * e.achievement_mult(), "clique com bônus de prestígio")
	near(e.prestige_gain(), 0.0, "sem ganho novo logo após recomeçar")
