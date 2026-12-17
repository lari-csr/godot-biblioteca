extends SceneTree
# Gera os dados (.tres) e a cena do jogador. SOBRESCREVE o que existe em data/.
# godot --headless --path . -s res://tools/build_data.gd
# Depois de gerar, ajuste direto nos .tres pelo Inspector.


var st: Dictionary = {}     # status
var it: Dictionary = {}     # itens
var sk: Dictionary = {}     # habilidades
var qs: Dictionary = {}     # missões


func _init() -> void:
	_status()
	_items()
	_enemies()
	_recipes_and_npcs()
	_skills()
	_quests()
	_player()
	print("dados gerados")
	quit()


func _save(res: Resource, path: String) -> Resource:
	DirAccess.make_dir_recursive_absolute(path.get_base_dir())
	var err := ResourceSaver.save(res, path)
	if err != OK:
		push_error("falhou %s: %s" % [path, error_string(err)])
	res.take_over_path(path)
	return res


# --- status ---

func _st(id: String, title: String, color: Color, letter: String, dur: float, debuff: bool,
		dmg: float = 0.0, interval: float = 1.0, speed: float = 1.0, mods: Dictionary = {}) -> void:
	var e := StatusEffectData.new()
	e.id = id
	e.display_name = title
	e.color = color
	e.letter = letter
	e.duration = dur
	e.is_debuff = debuff
	e.damage_per_tick = dmg
	e.tick_interval = interval
	e.speed_mult = speed
	for k in mods:
		e.stat_mods[StringName(k)] = float(mods[k])
	st[id] = _save(e, "res://data/status/%s.tres" % id)


func _status() -> void:
	_st("veneno", "Veneno", Color(0.45, 0.85, 0.3), "V", 6.0, true, 2.0, 1.0)
	_st("queimadura", "Queimadura", Color(1.0, 0.5, 0.15), "Q", 4.0, true, 4.0, 1.0)
	_st("lentidao", "Lentidão", Color(0.45, 0.65, 1.0), "L", 4.0, true, 0.0, 1.0, 0.5)
	_st("forca_temp", "Força temporária", Color(0.95, 0.3, 0.3), "F", 15.0, false, 0.0, 1.0, 1.0, {"forca": 6})


# --- itens ---

func _it(id: String, title: String, type: int, icon: int, color: Color, price: int, desc: String,
		slot: int = ItemData.Slot.NONE, rarity: int = ItemData.Rarity.COMMON, ranges: Dictionary = {}) -> ItemData:
	var d := ItemData.new()
	d.id = id
	d.display_name = title
	d.type = type as ItemData.Type
	d.icon = icon as ItemData.Icon
	d.color = color
	d.price = price
	d.description = desc
	d.slot = slot as ItemData.Slot
	d.rarity = rarity as ItemData.Rarity
	d.stackable = type == ItemData.Type.MATERIAL or type == ItemData.Type.CONSUMABLE
	for k in ranges:
		d.stat_ranges[StringName(k)] = ranges[k]
	return d


func _items() -> void:
	var list: Array[ItemData] = []
	# materiais
	list.append(_it("gosma", "Gosma", ItemData.Type.MATERIAL, ItemData.Icon.SLIME, Color(0.45, 0.85, 0.4), 3, "Pegajosa. Serve para poções."))
	list.append(_it("couro", "Couro", ItemData.Type.MATERIAL, ItemData.Icon.LEATHER, Color(0.6, 0.4, 0.25), 6, "Couro de lobo."))
	list.append(_it("presa", "Presa", ItemData.Type.MATERIAL, ItemData.Icon.FANG, Color(0.95, 0.92, 0.8), 8, "Afiada."))
	list.append(_it("seda", "Seda", ItemData.Type.MATERIAL, ItemData.Icon.SILK, Color(0.92, 0.92, 1.0), 10, "Fio de aranha, resistente."))
	list.append(_it("minerio", "Minério de ferro", ItemData.Type.MATERIAL, ItemData.Icon.ORE, Color(0.85, 0.55, 0.35), 8, "Para o ferreiro."))
	list.append(_it("erva", "Erva", ItemData.Type.MATERIAL, ItemData.Icon.HERB, Color(0.35, 0.75, 0.35), 4, "Erva medicinal."))
	# consumíveis
	var p := _it("pocao_vida", "Poção de vida", ItemData.Type.CONSUMABLE, ItemData.Icon.POTION, Color(0.9, 0.2, 0.25), 15, "Recupera 40 de vida.")
	p.heal_hp = 40
	list.append(p)
	p = _it("pocao_mana", "Poção de mana", ItemData.Type.CONSUMABLE, ItemData.Icon.POTION, Color(0.25, 0.45, 0.95), 15, "Recupera 30 de mana.")
	p.heal_mp = 30
	list.append(p)
	p = _it("antidoto", "Antídoto", ItemData.Type.CONSUMABLE, ItemData.Icon.POTION, Color(0.4, 0.85, 0.5), 12, "Cura veneno, queimadura e lentidão.")
	p.cures_debuffs = true
	list.append(p)
	p = _it("tonico_forca", "Tônico de força", ItemData.Type.CONSUMABLE, ItemData.Icon.POTION, Color(1.0, 0.55, 0.2), 30, "+6 de força por 15 segundos.")
	p.apply_status = st["forca_temp"]
	list.append(p)
	# missão
	var carta := _it("carta", "Carta do Tomé", ItemData.Type.QUEST, ItemData.Icon.LETTER, Color(0.95, 0.9, 0.75), 0, "Para a Marta. Não abra!")
	carta.stackable = false
	list.append(carta)
	# equipamentos
	var E := ItemData.Type.EQUIPMENT
	list.append(_it("espada_madeira", "Espada de madeira", E, ItemData.Icon.SWORD, Color(0.7, 0.5, 0.3), 15, "De treino.", ItemData.Slot.WEAPON, ItemData.Rarity.COMMON, {"forca": Vector2(2, 3)}))
	list.append(_it("espada_ferro", "Espada de ferro", E, ItemData.Icon.SWORD, Color(0.8, 0.82, 0.85), 80, "Confiável.", ItemData.Slot.WEAPON, ItemData.Rarity.COMMON, {"forca": Vector2(4, 6)}))
	list.append(_it("lamina_presa", "Lâmina de presa", E, ItemData.Icon.SWORD, Color(0.95, 0.92, 0.75), 180, "Leve e cruel.", ItemData.Slot.WEAPON, ItemData.Rarity.RARE, {"forca": Vector2(6, 9), "agilidade": Vector2(1, 3)}))
	list.append(_it("espada_flamejante", "Espada flamejante", E, ItemData.Icon.SWORD, Color(1.0, 0.45, 0.15), 600, "Ainda está quente.", ItemData.Slot.WEAPON, ItemData.Rarity.EPIC, {"forca": Vector2(10, 14), "mana": Vector2(5, 10)}))
	list.append(_it("capuz_couro", "Capuz de couro", E, ItemData.Icon.HOOD, Color(0.55, 0.38, 0.22), 20, "Protege da chuva.", ItemData.Slot.HEAD, ItemData.Rarity.COMMON, {"defesa": Vector2(1, 2)}))
	list.append(_it("elmo_ferro", "Elmo de ferro", E, ItemData.Icon.HELMET, Color(0.7, 0.72, 0.78), 150, "Pesado, mas seguro.", ItemData.Slot.HEAD, ItemData.Rarity.RARE, {"defesa": Vector2(3, 5), "vida": Vector2(5, 12)}))
	list.append(_it("tunica", "Túnica", E, ItemData.Icon.ARMOR, Color(0.45, 0.55, 0.8), 20, "Roupa simples.", ItemData.Slot.BODY, ItemData.Rarity.COMMON, {"defesa": Vector2(1, 2)}))
	list.append(_it("armadura_couro", "Armadura de couro", E, ItemData.Icon.ARMOR, Color(0.6, 0.42, 0.25), 90, "Firme e leve.", ItemData.Slot.BODY, ItemData.Rarity.COMMON, {"defesa": Vector2(3, 4)}))
	list.append(_it("cota_seda", "Cota de seda", E, ItemData.Icon.ARMOR, Color(0.88, 0.88, 1.0), 220, "Seda trançada, quase não pesa.", ItemData.Slot.BODY, ItemData.Rarity.RARE, {"defesa": Vector2(4, 6), "agilidade": Vector2(2, 3)}))
	list.append(_it("couraca_guardiao", "Couraça do guardião", E, ItemData.Icon.ARMOR, Color(0.95, 0.75, 0.3), 700, "Lendária.", ItemData.Slot.BODY, ItemData.Rarity.EPIC, {"defesa": Vector2(8, 11), "vida": Vector2(20, 35)}))
	list.append(_it("anel_simples", "Anel simples", E, ItemData.Icon.RING, Color(0.8, 0.75, 0.5), 40, "Dá sorte (ou não).", ItemData.Slot.ACCESSORY, ItemData.Rarity.COMMON, {"agilidade": Vector2(1, 2)}))
	list.append(_it("amuleto_presa", "Amuleto de presa", E, ItemData.Icon.AMULET, Color(0.95, 0.92, 0.8), 160, "Feito com presas de lobo.", ItemData.Slot.ACCESSORY, ItemData.Rarity.RARE, {"forca": Vector2(2, 3), "agilidade": Vector2(1, 3)}))
	list.append(_it("anel_arcano", "Anel arcano", E, ItemData.Icon.RING, Color(0.7, 0.45, 1.0), 550, "Brilha no escuro.", ItemData.Slot.ACCESSORY, ItemData.Rarity.EPIC, {"mana": Vector2(15, 25), "forca": Vector2(2, 4)}))
	for d in list:
		it[String(d.id)] = _save(d, "res://data/items/%s.tres" % d.id)


# --- inimigos ---

func _loot(name: String, rows: Array, gmin: int, gmax: int) -> LootTable:
	var t := LootTable.new()
	t.gold_min = gmin
	t.gold_max = gmax
	for r: Array in rows:
		var e := LootEntry.new()
		e.item = it[r[0]]
		e.chance = r[1]
		e.min_count = r[2] if r.size() > 2 else 1
		e.max_count = r[3] if r.size() > 3 else e.min_count
		t.entries.append(e)
	return _save(t, "res://data/loot/%s.tres" % name)


func _stats(f: float, d: float, a: float, v: float, m: float, gf: float, gd: float, ga: float, gv: float, gm: float) -> StatsData:
	var s := StatsData.new()
	s.forca = f
	s.defesa = d
	s.agilidade = a
	s.vida = v
	s.mana = m
	s.forca_growth = gf
	s.defesa_growth = gd
	s.agilidade_growth = ga
	s.vida_growth = gv
	s.mana_growth = gm
	return s


func _enemies() -> void:
	var e := EnemyData.new()
	e.id = &"slime"
	e.display_name = "Slime"
	e.color = Color(0.4, 0.85, 0.45)
	e.look = EnemyData.Look.SLIME
	e.size = 13
	e.stats = _stats(4, 0, 0, 22, 0, 1, 0, 0, 8, 0)
	e.speed = 45
	e.aggro_radius = 140
	e.xp_base = 8
	e.xp_per_level = 4
	e.loot = _loot("slime", [["gosma", 0.8, 1, 2], ["erva", 0.3], ["pocao_vida", 0.1], ["espada_madeira", 0.05]], 1, 4)
	_save(e, "res://data/enemies/slime.tres")
	e = EnemyData.new()
	e.id = &"lobo"
	e.display_name = "Lobo"
	e.color = Color(0.55, 0.55, 0.6)
	e.look = EnemyData.Look.BEAST
	e.size = 15
	e.stats = _stats(6, 1, 5, 30, 0, 1.5, 0.5, 0.5, 10, 0)
	e.speed = 95
	e.aggro_radius = 200
	e.attack_cooldown = 1.0
	e.hit_status = st["lentidao"]
	e.hit_status_chance = 0.2
	e.xp_base = 15
	e.xp_per_level = 6
	e.loot = _loot("lobo", [["couro", 0.7, 1, 2], ["presa", 0.5], ["pocao_vida", 0.1], ["capuz_couro", 0.06],
		["anel_simples", 0.05], ["lamina_presa", 0.03]], 3, 8)
	_save(e, "res://data/enemies/lobo.tres")
	e = EnemyData.new()
	e.id = &"aranha"
	e.display_name = "Aranha"
	e.color = Color(0.45, 0.25, 0.5)
	e.look = EnemyData.Look.SPIDER
	e.size = 14
	e.stats = _stats(7, 2, 3, 35, 0, 2, 0.5, 0.3, 12, 0)
	e.speed = 70
	e.hit_status = st["veneno"]
	e.hit_status_chance = 0.35
	e.xp_base = 22
	e.xp_per_level = 8
	e.loot = _loot("aranha", [["seda", 0.7, 1, 2], ["minerio", 0.3], ["antidoto", 0.15], ["cota_seda", 0.04],
		["anel_arcano", 0.015], ["espada_flamejante", 0.01], ["couraca_guardiao", 0.01]], 5, 12)
	_save(e, "res://data/enemies/aranha.tres")


# --- receitas, loja e NPCs ---

func _amount(id: String, n: int) -> ItemAmount:
	var a := ItemAmount.new()
	a.item = it[id]
	a.count = n
	return a


func _recipe(result: String, n: int, ings: Array, gold: int) -> RecipeData:
	var r := RecipeData.new()
	r.result = it[result]
	r.result_count = n
	r.gold_cost = gold
	for x: Array in ings:
		r.ingredients.append(_amount(x[0], x[1]))
	return _save(r, "res://data/recipes/%s.tres" % result)


## entrance: porta do prédio (fora) quando pos fica num interior.
func _step(h: int, pos: Vector2, place: String, entrance := Vector2.ZERO) -> RoutineStep:
	var s := RoutineStep.new()
	s.hour = h
	s.position = pos
	s.place = place
	s.entrance = entrance
	return s


func _npc(id: String, title: String, shirt: Color, hair: Color, steps: Array[RoutineStep],
		lines: Array) -> NpcData:
	var n := NpcData.new()
	n.id = id
	n.display_name = title
	n.shirt = shirt
	n.hair = hair
	n.routine = steps
	n.hostile_lines.assign(lines[0])
	n.neutral_lines.assign(lines[1])
	n.friendly_lines.assign(lines[2])
	n.hero_lines.assign(lines[3])
	return n


func _recipes_and_npcs() -> void:
	# portas dos prédios (lado de fora), iguais às de game/main.gd
	const LOJA := Vector2(590, 300)
	const FORJA := Vector2(990, 300)
	const TAVERNA := Vector2(330, 1140)
	const CASA_LIA := Vector2(790, 1150)
	const CASA_TOME := Vector2(1110, 1150)
	var recipes: Array[RecipeData] = [
		_recipe("espada_ferro", 1, [["minerio", 3], ["couro", 1]], 10),
		_recipe("elmo_ferro", 1, [["minerio", 4], ["couro", 2]], 20),
		_recipe("armadura_couro", 1, [["couro", 4], ["seda", 1]], 0),
		_recipe("lamina_presa", 1, [["espada_ferro", 1], ["presa", 3]], 30),
		_recipe("amuleto_presa", 1, [["presa", 2], ["seda", 2]], 0),
		_recipe("pocao_vida", 2, [["erva", 2], ["gosma", 1]], 0),
	]
	var shop := ShopData.new()
	shop.display_name = "Loja da Marta"
	for id in ["pocao_vida", "pocao_mana", "antidoto", "tonico_forca", "espada_ferro", "tunica", "capuz_couro",
			"anel_simples", "minerio", "erva"]:
		shop.stock.append(it[id])
	_save(shop, "res://data/shops/marta.tres")

	var marta := _npc("marta", "Marta (loja)", Color(0.85, 0.4, 0.5), Color(0.75, 0.35, 0.15),
		[_step(6, Vector2(2200, 2105), "loja", LOJA), _step(18, Vector2(700, 560), "praça"),
		_step(21, Vector2(5150, 2240), "taverna", TAVERNA), _step(23, Vector2(2460, 2320), "casa", LOJA)],
		[["Hmpf. Compre e vá embora."], ["Bem-vindo! Dê uma olhada.", "Tenho poções fresquinhas."],
		["Olha quem chegou! Separei umas coisas boas.", "Para você, preço de amigo."],
		["O herói da vila! Leve o que quiser, com desconto."]])
	marta.role = NpcData.Role.SHOP
	marta.shop = shop
	_save(marta, "res://data/npcs/marta.tres")

	var bruno := _npc("bruno", "Bruno (ferreiro)", Color(0.35, 0.35, 0.4), Color(0.15, 0.1, 0.05),
		[_step(6, Vector2(3600, 2130), "forja", FORJA), _step(17, Vector2(5300, 2240), "taverna", TAVERNA),
		_step(22, Vector2(3950, 2300), "casa", FORJA)],
		[["Não tenho tempo para você."], ["Traga material e eu forjo.", "O fogo está bom hoje."],
		["Ei, amigo! Bora forjar algo?"], ["Vou fazer minha melhor peça para você."]])
	bruno.role = NpcData.Role.SMITH
	bruno.recipes = recipes
	_save(bruno, "res://data/npcs/bruno.tres")

	var lia := _npc("lia", "Lia", Color(0.35, 0.7, 0.45), Color(0.9, 0.8, 0.4),
		[_step(7, Vector2(6600, 2200), "casa", CASA_LIA), _step(9, Vector2(760, 650), "praça"),
		_step(16, Vector2(1380, 620), "portão"), _step(20, Vector2(6600, 2200), "casa", CASA_LIA)],
		[["Você de novo?"], ["Os campos a leste estão perigosos.", "Cuidado lá fora."],
		["Obrigada por ajudar a vila!"], ["Todo mundo fala de você!"]])
	_save(lia, "res://data/npcs/lia.tres")

	var tome := _npc("tome", "Velho Tomé", Color(0.55, 0.45, 0.7), Color(0.85, 0.85, 0.85),
		[_step(8, Vector2(560, 650), "praça"), _step(12, Vector2(8100, 2200), "casa", CASA_TOME),
		_step(14, Vector2(560, 650), "praça"), _step(19, Vector2(5000, 2100), "taverna", TAVERNA),
		_step(22, Vector2(8100, 2200), "casa", CASA_TOME)],
		[["Hum..."], ["Ah, um rosto novo.", "No meu tempo, a vila era maior."],
		["Sente aqui, conto uma história."], ["Vão cantar sobre você um dia."]])
	_save(tome, "res://data/npcs/tome.tres")


# --- habilidades ---

func _sk(id: String, title: String, letter: String, color: Color, kind: int, pos: Vector2i, desc: String,
		req: Array = [], level: int = 1) -> SkillData:
	var s := SkillData.new()
	s.id = id
	s.display_name = title
	s.letter = letter
	s.color = color
	s.kind = kind as SkillData.Kind
	s.tree_pos = pos
	s.description = desc
	s.required_level = level
	for r in req:
		s.requires.append(sk[r])
	sk[id] = s
	return s


func _skills() -> void:
	var P := SkillData.Kind.PASSIVE
	var A := SkillData.Kind.ACTIVE
	var s := _sk("forca_bruta", "Força bruta", "F", Color(0.9, 0.35, 0.3), P, Vector2i(0, 0), "Bate mais forte.")
	s.stat_mods[Stat.FORCA] = 3
	s = _sk("golpe_giratorio", "Golpe giratório", "G", Color(0.95, 0.5, 0.3), A, Vector2i(0, 1), "Acerta todos em volta.", ["forca_bruta"])
	s.effect = SkillData.Effect.AREA
	s.power = 1.6
	s.radius = 85
	s.mana_cost = 8
	s.cooldown = 4
	s = _sk("furia", "Fúria", "R", Color(1.0, 0.25, 0.2), A, Vector2i(0, 2), "Força temporária por 15 s.", ["golpe_giratorio"], 4)
	s.effect = SkillData.Effect.BUFF
	s.status = st["forca_temp"]
	s.mana_cost = 12
	s.cooldown = 20
	s = _sk("vigor", "Vigor", "V", Color(0.4, 0.8, 0.45), P, Vector2i(1, 0), "Mais vida.")
	s.stat_mods[Stat.VIDA] = 25
	s = _sk("pele_pedra", "Pele de pedra", "P", Color(0.6, 0.6, 0.65), P, Vector2i(1, 1), "Mais defesa.", ["vigor"])
	s.stat_mods[Stat.DEFESA] = 4
	s = _sk("reflexos", "Reflexos", "X", Color(0.95, 0.85, 0.35), P, Vector2i(1, 2), "Mais agilidade (desvio).", ["pele_pedra"], 3)
	s.stat_mods[Stat.AGILIDADE] = 4
	s = _sk("mente", "Mente clara", "M", Color(0.4, 0.55, 1.0), P, Vector2i(2, 0), "Mais mana.")
	s.stat_mods[Stat.MANA] = 20
	s = _sk("cura", "Cura", "C", Color(0.45, 0.95, 0.6), A, Vector2i(2, 1), "Recupera 35 de vida.", ["mente"])
	s.effect = SkillData.Effect.HEAL
	s.power = 35
	s.mana_cost = 10
	s.cooldown = 8
	s = _sk("bola_fogo", "Bola de fogo", "B", Color(1.0, 0.55, 0.15), A, Vector2i(2, 2), "Projétil que queima.", ["cura"], 3)
	s.effect = SkillData.Effect.PROJECTILE
	s.power = 2.0
	s.status = st["queimadura"]
	s.mana_cost = 10
	s.cooldown = 2.5
	for id in sk:
		_save(sk[id], "res://data/skills/%s.tres" % id)


# --- missões ---

func _obj(kind: int, target: String, item: String, amount: int, text: String) -> QuestObjective:
	var o := QuestObjective.new()
	o.kind = kind as QuestObjective.Kind
	o.target_id = target
	if item != "":
		o.item = it[item]
	o.amount = amount
	o.text = text
	return o


func _quest(id: String, title: String, giver: String, desc: String, objs: Array[QuestObjective],
		xp: int, gold: int, items: Array, rep: int, offer: String, progress: String, done: String) -> QuestData:
	var q := QuestData.new()
	q.id = id
	q.title = title
	q.giver = giver
	q.description = desc
	q.objectives = objs
	q.reward_xp = xp
	q.reward_gold = gold
	for x: Array in items:
		q.reward_items.append(_amount(x[0], x[1]))
	q.reward_reputation = rep
	q.offer_text = offer
	q.progress_text = progress
	q.done_text = done
	qs[id] = q
	return q


func _quests() -> void:
	var K := QuestObjective.Kind
	_quest("gosma", "Gosma demais", "lia", "Os slimes estão comendo a horta. Derrote 3.",
		[_obj(K.KILL, "slime", "", 3, "Derrotar slimes")], 40, 25, [["pocao_vida", 2]], 10,
		"Os slimes estão comendo nossa horta! Pode derrotar 3 deles? Ficam logo depois do portão, a leste.",
		"Ainda tem slime na horta...", "Ufa! A horta agradece. Tome, umas poções.")
	var q := _quest("lobos", "Lobos na trilha", "lia", "Lobos atacam quem passa. Derrote 3 e traga 2 couros.",
		[_obj(K.KILL, "lobo", "", 3, "Derrotar lobos"), _obj(K.COLLECT, "", "couro", 2, "Coletar couro")],
		120, 60, [["amuleto_presa", 1]], 15,
		"Agora são os lobos. Derrote 3 e traga 2 couros para o Bruno fazer botas para a guarda.",
		"Os lobos ainda uivam à noite.", "Você é corajoso! Este amuleto é seu.")
	q.requires = qs["gosma"]
	q.min_level = 2
	q = _quest("recado", "Recado ao ferreiro", "tome", "O Tomé quer saber se o Bruno vai à festa.",
		[_obj(K.TALK, "bruno", "", 1, "Falar com o Bruno")], 20, 10, [], 5,
		"Pode perguntar ao Bruno se ele vai à festa? Minhas pernas já não ajudam.",
		"Já falou com o Bruno? Ele fica na forja de dia.", "Ele vai? Ótimo! Obrigado, jovem.")
	q = _quest("carta", "Carta para a Marta", "tome", "Leve a carta do Tomé até a Marta.",
		[_obj(K.DELIVER, "marta", "carta", 1, "Entregar a carta à Marta")], 50, 30, [], 10,
		"Leve esta carta à Marta, da loja. E não leia!",
		"A carta chegou?", "Uma carta do Tomé? Que fofo... digo, obrigada!")
	q.requires = qs["recado"]
	q.turn_in = &"marta"
	q.start_items.append(_amount("carta", 1))
	q = _quest("seda", "Seda para o inverno", "tome", "O Tomé precisa de 3 sedas de aranha para um cobertor.",
		[_obj(K.COLLECT, "", "seda", 3, "Coletar seda")], 150, 40, [["cota_seda", 1]], 15,
		"O inverno vem aí. Me traga 3 sedas das aranhas, lá no fundo dos campos.",
		"Nada de seda ainda?", "Que maciez! Tome, era minha quando jovem.")
	q.requires = qs["carta"]
	for id in qs:
		_save(qs[id], "res://data/quests/%s.tres" % id)


# --- jogador ---

func _player() -> void:
	var base := _stats(5, 2, 3, 60, 30, 0.5, 0.3, 0.2, 6, 3)
	_save(base, "res://data/player_stats.tres")
	var curve := LevelCurve.new()
	_save(curve, "res://data/level_curve.tres")

	var root := CharacterBody2D.new()
	root.name = "Player"
	root.set_script(load("res://game/player.gd"))
	var stats := CharacterStats.new()
	stats.name = "Stats"
	stats.base = base
	stats.curve = curve
	var status := StatusEffects.new()
	status.name = "Status"
	status.stats = stats
	var inv := Inventory.new()
	inv.name = "Inventory"
	inv.size = 24
	var equip := Equipment.new()
	equip.name = "Equipment"
	equip.stats = stats
	var wallet := Wallet.new()
	wallet.name = "Wallet"
	wallet.gold = 50
	var tree := SkillTree.new()
	tree.name = "SkillTree"
	tree.stats = stats
	tree.points = 1
	var list: Array[SkillData] = []
	for id in sk:
		list.append(sk[id])
	tree.skills = list
	var bar := SkillBar.new()
	bar.name = "SkillBar"
	bar.tree = tree
	bar.stats = stats
	var inter := Interactor.new()
	inter.name = "Interactor"
	var cam := Camera2D.new()
	cam.name = "Camera2D"
	cam.position_smoothing_enabled = true
	for n: Node in [stats, status, inv, equip, wallet, tree, bar, inter, cam]:
		root.add_child(n)
		n.owner = root
	root.set("stats", stats)
	root.set("status", status)
	root.set("inventory", inv)
	root.set("equipment", equip)
	root.set("wallet", wallet)
	root.set("skill_tree", tree)
	root.set("skill_bar", bar)
	root.set("interactor", inter)
	var ps := PackedScene.new()
	ps.pack(root)
	print("player: ", error_string(ResourceSaver.save(ps, "res://game/player.tscn")))
	root.free()
