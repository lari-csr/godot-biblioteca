extends SceneTree
# Testa os sistemas sem abrir janela.
# godot --headless --path . -s res://tools/smoke_test.gd

var fails: int = 0


func ok(cond: bool, what: String) -> void:
	print(("ok    " if cond else "FALHA ") + what)
	if not cond:
		fails += 1


func item(id: String) -> ItemData:
	return load("res://data/items/%s.tres" % id)


func _initialize() -> void:
	await process_frame
	_stats()
	_items()
	_economy()
	_skills()
	_quests()
	_world()
	await _save()
	print("\nTUDO OK (0 falhas)" if fails == 0 else "\n%d FALHA(S)" % fails)
	quit(1 if fails > 0 else 0)


func _make_stats() -> CharacterStats:
	var s := CharacterStats.new()
	s.base = load("res://data/player_stats.tres")
	s.curve = load("res://data/level_curve.tres")
	root.add_child(s)
	return s


func _stats() -> void:
	var s := _make_stats()
	ok(s.get_stat(Stat.FORCA) == 5.0 and s.hp == 60.0, "atributos base (força 5, vida 60)")
	var need := s.xp_needed()
	ok(need == 40, "XP para nível 2 = 40")
	s.add_xp(need + 5)
	ok(s.level == 2 and s.xp == 5 and s.points == 3, "sobe de nível, sobra XP, ganha 3 pontos")
	ok(is_equal_approx(s.get_stat(Stat.VIDA), 66.0), "vida cresce por nível (+6)")
	s.allocate(Stat.FORCA)
	ok(s.points == 2 and is_equal_approx(s.get_stat(Stat.FORCA), 6.5 + 0.0), "ponto em força (+1, com crescimento 0,5)")
	s.add_xp(100000)
	ok(s.level > 5, "muito XP sobe vários níveis (nível %d)" % s.level)
	s.set_modifier(&"equip", {Stat.DEFESA: 10.0})
	var before := s.hp
	var dmg := s.take_hit(20.0, false)
	ok(dmg == roundf(20.0 - s.get_stat(Stat.DEFESA) * 0.5) and s.hp == before - dmg, "defesa reduz o dano (%d)" % int(dmg))
	ok(s.take_hit(1.0, false) == 1.0, "dano mínimo 1")
	# status
	var st := StatusEffects.new()
	st.stats = s
	root.add_child(st)
	st.apply(load("res://data/status/veneno.tres"))
	var hp := s.hp
	st._process(1.05)
	ok(s.hp == hp - 2.0, "veneno tira 2 por segundo")
	st.apply(load("res://data/status/lentidao.tres"))
	ok(is_equal_approx(s.speed_mult(), 0.5), "lentidão = metade da velocidade")
	var f := s.get_stat(Stat.FORCA)
	st.apply(load("res://data/status/forca_temp.tres"))
	ok(is_equal_approx(s.get_stat(Stat.FORCA), f + 6.0), "força temporária +6")
	st._process(20.0)
	ok(st.active.is_empty() and is_equal_approx(s.get_stat(Stat.FORCA), f) and s.speed_mult() == 1.0, "efeitos acabam")
	st.apply(load("res://data/status/veneno.tres"))
	st.apply(load("res://data/status/forca_temp.tres"))
	st.clear_debuffs()
	ok(st.active.size() == 1 and st.has(&"forca_temp"), "antídoto tira só os ruins")


func _items() -> void:
	var sword := item("espada_ferro")
	var ok_range := true
	for i in 30:
		var v := float(ItemStack.create(sword).stats[Stat.FORCA])
		ok_range = ok_range and v >= 4.0 and v <= 6.0
	ok(ok_range, "atributo sorteado dentro da faixa 4–6")
	var inv := Inventory.new()
	inv.size = 6
	root.add_child(inv)
	ok(inv.add_item(item("erva"), 25) == 0 and inv.get_slot(0).count == 20 and inv.get_slot(1).count == 5, "empilha até 20")
	ok(inv.add_item(sword, 2) == 0 and inv.get_slot(2).count == 1 and inv.get_slot(3).count == 1, "equipamento não empilha")
	ok(inv.add_item(item("couro"), 3) == 0 and inv.free_slots() == 1, "espaços livres")
	ok(inv.add_item(sword, 3) == 2, "sobra quando enche")
	# transferências
	ok(not Inventory.transfer(inv, 1, inv, 0, -1), "não junta em pilha cheia")
	ok(Inventory.transfer(inv, 0, inv, 1, -1) and inv.get_slot(1).count == 20 and inv.get_slot(0).count == 5, "junta até o limite")
	Inventory.transfer(inv, 1, inv, 0, -1)
	inv.take_at(5)
	ok(Inventory.transfer(inv, 0, inv, 5, 10) and inv.get_slot(0).count == 10 and inv.get_slot(5).count == 10, "divide a pilha")
	var a := inv.get_slot(2)
	var b := inv.get_slot(4)
	ok(Inventory.transfer(inv, 2, inv, 4) and inv.get_slot(4) == a and inv.get_slot(2) == b, "troca itens diferentes")
	var chest := Inventory.new()
	chest.size = 4
	root.add_child(chest)
	ok(Inventory.transfer(inv, 4, chest, 0) and chest.get_slot(0) == a and inv.get_slot(4) == null, "move para o baú")
	ok(inv.remove_item(item("erva"), 15) and inv.count_item(item("erva")) == 10, "remove quantidade")
	ok(not inv.remove_item(item("erva"), 99), "não remove se não tem")
	# equipamento
	var s := _make_stats()
	var eq := Equipment.new()
	eq.stats = s
	root.add_child(eq)
	var f := s.get_stat(Stat.FORCA)
	var st := ItemStack.create(sword)
	ok(eq.equip(st) == null and s.get_stat(Stat.FORCA) == f + float(st.stats[Stat.FORCA]), "equipar soma força")
	ok(not eq.can_equip(ItemStack.create(item("erva"))), "erva não equipa")
	var st2 := ItemStack.create(item("lamina_presa"))
	ok(eq.equip(st2) == st, "trocar devolve o anterior")
	eq.unequip(ItemData.Slot.WEAPON)
	ok(s.get_stat(Stat.FORCA) == f, "desequipar volta ao normal")
	# uso
	s.take_true_damage(50)
	var hp := s.hp
	ok(ItemUse.use(item("pocao_vida"), s) and s.hp == hp + 40.0, "poção cura 40")
	ok(not ItemUse.use(item("couro"), s), "couro não se usa")
	# loot
	var lt: LootTable = load("res://data/loot/slime.tres")
	var got := 0
	for i in 200:
		for x in lt.roll():
			if x.item.id == &"gosma":
				got += 1
	ok(got > 120 and got < 190, "slime solta gosma ~80%% (%d de 200)" % got)
	# salvar
	var d := inv.to_dict()
	var inv2 := Inventory.new()
	inv2.size = 6
	inv2.from_dict(d)
	ok(inv2.count_item(item("erva")) == 10 and inv2.count_item(sword) == inv.count_item(sword), "inventário salva e carrega")


func _economy() -> void:
	var inv := Inventory.new()
	root.add_child(inv)
	var w := Wallet.new()
	w.gold = 100
	root.add_child(w)
	var rep := Reputation.new()
	root.add_child(rep)
	var shop: ShopData = load("res://data/shops/marta.tres")
	var potion := item("pocao_vida")
	ok(Shop.buy(potion, inv, w, rep) == "" and w.gold == 85, "compra poção por 15")
	ok(Shop.sell_price(inv.get_slot(0), shop, rep) == 6, "vende por 40% (6)")
	rep.add(30)
	ok(Shop.buy_price(potion, rep) == 14 and rep.tier() == Reputation.Tier.FRIENDLY, "amigável: 10% mais barato")
	rep.add(-60)
	ok(Shop.buy_price(potion, rep) == 20, "desconfiada: 30% mais caro")
	ok(Shop.sell(inv, 0, 1, shop, w, rep) > 0 and inv.count_item(potion) == 0, "vende")
	w.gold = 0
	ok(Shop.buy(potion, inv, w) != "", "sem dinheiro não compra")
	# crafting
	var r: RecipeData = load("res://data/recipes/espada_ferro.tres")
	ok(Crafting.missing(r, inv).size() == 2, "mostra 2 ingredientes faltando")
	inv.add_item(item("minerio"), 3)
	inv.add_item(item("couro"), 1)
	ok(not Crafting.can_craft(r, inv, w), "falta dinheiro (10)")
	w.gold = 10
	ok(Crafting.craft(r, inv, w) == "" and inv.count_item(item("espada_ferro")) == 1 and inv.count_item(item("minerio")) == 0 and w.gold == 0, "forja espada de ferro")


func _skills() -> void:
	var s := _make_stats()
	var tree := SkillTree.new()
	tree.stats = s
	for f in DirAccess.get_files_at("res://data/skills"):
		tree.skills.append(load("res://data/skills/" + f.trim_suffix(".remap")))
	root.add_child(tree)
	var golpe := tree.find(&"golpe_giratorio")
	var forca := tree.find(&"forca_bruta")
	ok(tree.can_learn(golpe).begins_with("Precisa de"), "pré-requisito bloqueia")
	ok(tree.can_learn(forca).begins_with("Faltam"), "sem pontos bloqueia")
	tree.add_points(3)
	var f := s.get_stat(Stat.FORCA)
	ok(tree.learn(forca) and s.get_stat(Stat.FORCA) == f + 3.0, "passiva dá +3 força")
	ok(tree.learn(golpe), "libera golpe giratório")
	ok(tree.can_learn(tree.find(&"furia")).begins_with("Precisa do nível"), "nível mínimo bloqueia")
	var bar := SkillBar.new()
	bar.tree = tree
	bar.stats = s
	root.add_child(bar)
	bar.auto_assign(golpe)
	bar.auto_assign(forca)
	ok(bar.slots[0] == golpe and bar.slots[1] == null, "só ativas vão para a barra")
	var mp := s.mp
	ok(bar.try_use(0) and s.mp == mp - golpe.mana_cost, "usa e gasta mana")
	ok(not bar.try_use(0), "recarga bloqueia")
	bar._process(10.0)
	s.mp = 0
	ok(not bar.try_use(0), "sem mana bloqueia")


func _quests() -> void:
	var inv := Inventory.new()
	root.add_child(inv)
	var s := _make_stats()
	var w := Wallet.new()
	root.add_child(w)
	var rep := Reputation.new()
	root.add_child(rep)
	var log := QuestLog.new()
	log.inventory = inv
	log.stats = s
	log.wallet = w
	log.reputation = rep
	for id in ["gosma", "lobos", "recado", "carta", "seda"]:
		log.quests.append(load("res://data/quests/%s.tres" % id))
	root.add_child(log)
	var gosma := log.find(&"gosma")
	var lobos := log.find(&"lobos")
	ok(log.marker_for(&"lia") == "!" and log.available_from(&"lia").size() == 1, "Lia tem 1 missão (!)")
	ok(log.state(lobos) == QuestLog.State.LOCKED, "Lobos bloqueada até concluir Gosma")
	log.accept(gosma)
	ok(log.marker_for(&"lia") == "", "sem marcador durante a missão")
	for i in 3:
		log.notify_kill(&"slime")
	log.notify_kill(&"slime")
	ok(log.objective_progress(gosma, 0) == Vector2i(3, 3) and log.marker_for(&"lia") == "?", "3 slimes → ? para entregar")
	ok(log.turn_in(gosma) and s.level == 2 and w.gold == 25 and inv.count_item(item("pocao_vida")) == 2 and rep.value == 10, "recompensas: XP, dinheiro, item, reputação")
	ok(log.state(lobos) == QuestLog.State.AVAILABLE, "Lobos aparece depois (já no nível 2)")
	log.accept(lobos)
	for i in 3:
		log.notify_kill(&"lobo")
	ok(log.state(lobos) == QuestLog.State.ACTIVE, "falta coletar couro")
	inv.add_item(item("couro"), 2)
	ok(log.state(lobos) == QuestLog.State.READY, "coletou → pronta")
	ok(log.turn_in(lobos) and inv.count_item(item("couro")) == 0 and inv.count_item(item("amuleto_presa")) == 1, "entrega tira o couro e dá o amuleto")
	# falar e entregar
	var recado := log.find(&"recado")
	var carta := log.find(&"carta")
	log.accept(recado)
	log.notify_talk(&"bruno")
	ok(log.state(recado) == QuestLog.State.READY, "falar com o Bruno conclui")
	log.turn_in(recado)
	log.accept(carta)
	ok(inv.count_item(item("carta")) == 1, "recebe a carta ao aceitar")
	ok(log.marker_for(&"marta") == "", "Marta sem marcador antes de falar")
	log.notify_talk(&"marta")
	ok(inv.count_item(item("carta")) == 0 and log.marker_for(&"marta") == "?", "entregou a carta → ? na Marta")
	log.turn_in(carta)
	ok(log.state(log.find(&"seda")) == QuestLog.State.AVAILABLE and log.marker_for(&"tome") == "!", "corrente: Seda aparece")
	var d := log.to_dict()
	var log2 := QuestLog.new()
	log2.quests = log.quests
	log2.from_dict(JSON.parse_string(JSON.stringify(d)))
	ok(log2.state(carta) == QuestLog.State.DONE and log2.state(log.find(&"seda")) == QuestLog.State.AVAILABLE, "missões salvam e carregam")


func _world() -> void:
	var clock := GameClock.new()
	root.add_child(clock)
	ok(clock.hour() == 8 and clock.time_text() == "Dia 1 · 08:00", "começa às 8h")
	var hours: Array[int] = []
	clock.hour_changed.connect(func(h: int) -> void: hours.append(h))
	clock.advance(17 * 60.0)
	ok(clock.hour() == 1 and clock.day() == 2 and hours.size() >= 1, "vira o dia")
	var lia: NpcData = load("res://data/npcs/lia.tres")
	var r := NpcRoutine.new()
	r.steps = lia.routine
	ok(r.step_for(10).place == "praça" and r.step_for(3).place == "casa" and r.step_for(17).place == "portão", "rotina pela hora")
	var rep := Reputation.new()
	ok(lia.line_for(rep.tier()) in lia.neutral_lines, "fala neutra")


func _save() -> void:
	var scene: PackedScene = load("res://game/player.tscn")
	var p: Player = scene.instantiate()
	root.add_child(p)
	await process_frame
	p.inventory.add_item(item("espada_ferro"))
	p.equip_slot(0)
	p.inventory.add_item(item("pocao_vida"), 3)
	p.stats.add_xp(200)
	p.stats.allocate(Stat.VIDA)
	p.skill_tree.learn(p.skill_tree.find(&"vigor"))
	p.wallet.add(77)
	var sv := SaveGame.new()
	sv.path = "user://_teste.json"
	sv.targets.assign([p.stats, p.inventory, p.equipment, p.wallet, p.skill_tree, p.skill_bar])
	root.add_child(sv)
	var vida := p.stats.max_hp()
	var forca := p.stats.get_stat(Stat.FORCA)
	ok(sv.save_game(), "salva")
	var p2: Player = scene.instantiate()
	root.add_child(p2)
	await process_frame
	sv.targets.assign([p2.stats, p2.inventory, p2.equipment, p2.wallet, p2.skill_tree, p2.skill_bar])
	ok(sv.load_game(), "carrega")
	ok(p2.stats.level == p.stats.level and p2.wallet.gold == p.wallet.gold, "nível e dinheiro voltam")
	ok(is_equal_approx(p2.stats.max_hp(), vida) and is_equal_approx(p2.stats.get_stat(Stat.FORCA), forca), "atributos com equipamento e passiva voltam")
	ok(p2.inventory.count_item(item("pocao_vida")) == 3, "inventário volta")
	sv.delete_save()
	# jogador: usar e equipar
	var hp := p2.stats.hp
	p2.stats.take_true_damage(50)
	ok(p2.quick_potion() and p2.stats.hp > hp - 50, "Q usa poção")
