extends SceneTree
## Gera os .tres das cartas. Rodar: godot --headless --path . -s res://tools/build_data.gd
## Depois, dá para editar as cartas no Inspector (rodar de novo sobrescreve).

const D := "res://data/"
const A := CardData.Type.ATTACK
const S := CardData.Type.SKILL
const P := CardData.Type.POWER
const C := CardData.Type.CREATURE
const I := CardArt.Icon


func _initialize() -> void:
	for d in ["cards", "enemy", "creatures"]:
		DirAccess.make_dir_recursive_absolute(D + d)
	var by_id := {}
	var lib := CardLibrary.new()
	# id, nome, custo, tipo, precisa de alvo, ícone, cor, efeitos, removida, descrição
	var defs := [
		["golpe", "Golpe", 1, A, true, I.SWORD, Color(0.75, 0.75, 0.8), [dmg(6)], false, ""],
		["defender", "Defender", 1, S, false, I.SHIELD, Color(0.35, 0.6, 0.95), [blk(5)], false, ""],
		["golpe_duplo", "Golpe duplo", 1, A, true, I.CLAW, Color(0.85, 0.85, 0.9), [dmg(3), dmg(3)], false, "Causa 3 de dano duas vezes."],
		["bola_de_fogo", "Bola de fogo", 2, A, true, I.FIRE, Color(1, 0.5, 0.2), [dmg(12)], false, ""],
		["curar", "Curar", 1, S, false, I.HEART, Color(0.9, 0.3, 0.4), [heal(6)], true, ""],
		["pensar", "Pensar rápido", 0, S, false, I.CARDS, Color(0.6, 0.7, 0.95), [drw(2)], false, ""],
		["espinhos", "Escudo de espinhos", 2, S, true, I.SHIELD, Color(0.4, 0.75, 0.4), [blk(8), dmg(4)], false, ""],
		["vampiro", "Mordida vampírica", 2, A, true, I.SKULL, Color(0.6, 0.15, 0.25), [dmg(7), heal(4)], false, ""],
		["adrenalina", "Adrenalina", 0, S, false, I.BOLT, Color(1, 0.85, 0.3), [nrg(1), drw(1)], true, ""],
		["tempestade", "Tempestade", 2, A, true, I.WAVE, Color(0.3, 0.6, 0.9), [dmg(4), dmg(4), dmg(4)], false, "Causa 4 de dano três vezes."],
		["muralha", "Muralha", 2, S, false, I.SHIELD, Color(0.6, 0.6, 0.65), [blk(12)], false, ""],
		["investida", "Investida", 1, A, true, I.SWORD, Color(1, 0.6, 0.3), [dmg(4), drw(1)], false, ""],
		["pocao", "Poção", 0, S, false, I.POTION, Color(0.4, 0.85, 0.5), [heal(4)], true, ""],
		["furia", "Fúria", 3, A, true, I.FIRE, Color(0.9, 0.15, 0.1), [dmg(20)], false, ""],
		["foco", "Foco", 1, P, false, I.EYE, Color(0.6, 0.4, 0.85), [nrg(2), blk(3)], true, ""],
	]
	for d in defs:
		var c := card(d[0], d[1], d[2], d[3], d[4], d[5], d[6], d[7], d[8], d[9])
		by_id[d[0]] = save(c, D + "cards/" + d[0] + ".tres")
		lib.cards.append(by_id[d[0]])
	ResourceSaver.save(lib, D + "library.tres")

	# Baralho inicial (12 cartas).
	var starter := DeckData.new()
	for id in ["golpe", "golpe", "golpe", "golpe", "defender", "defender", "defender", "defender", "golpe_duplo", "bola_de_fogo", "pensar", "curar"]:
		starter.cards.append(by_id[id])
	ResourceSaver.save(starter, D + "starter_deck.tres")

	# Ações do inimigo (cartas também: a intenção vem dos efeitos).
	var enemy := DeckData.new()
	var edefs := [
		["mordida", "Mordida", [dmg(8)]],
		["garras", "Garras", [dmg(4), dmg(4)]],
		["casca", "Casca dura", [blk(9)]],
		["regenerar", "Regenerar", [heal(6), blk(3)]],
		["pancada", "Pancada", [dmg(14)]],
	]
	for e in edefs:
		var c := card(e[0], e[1], 0, A, true, I.CLAW, Color(0.5, 0.3, 0.6), e[2], false, "")
		enemy.cards.append(save(c, D + "enemy/" + e[0] + ".tres"))
	ResourceSaver.save(enemy, D + "enemy_actions.tres")

	# Criaturas com atributos (comparar).
	var set := DeckData.new()
	var cdefs := [
		["lobo", "Lobo cinzento", I.BEAST, Color(0.6, 0.6, 0.65), 6, 8, 2, 4],
		["coruja", "Coruja sábia", I.EYE, Color(0.65, 0.45, 0.25), 2, 7, 8, 3],
		["golem", "Golem de pedra", I.SHIELD, Color(0.55, 0.55, 0.5), 9, 1, 2, 10],
		["dragao", "Dragão jovem", I.FIRE, Color(0.85, 0.25, 0.2), 8, 6, 7, 7],
		["sereia", "Sereia", I.WAVE, Color(0.25, 0.7, 0.7), 3, 7, 8, 4],
		["arvore", "Árvore anciã", I.LEAF, Color(0.3, 0.6, 0.25), 7, 1, 6, 9],
		["fantasma", "Fantasma", I.MOON, Color(0.55, 0.45, 0.8), 1, 6, 9, 6],
		["fenix", "Fênix", I.FIRE, Color(1, 0.6, 0.15), 5, 9, 8, 3],
		["tubarao", "Tubarão", I.CLAW, Color(0.3, 0.45, 0.75), 8, 8, 1, 5],
		["urso", "Urso pardo", I.BEAST, Color(0.5, 0.33, 0.2), 9, 4, 1, 7],
		["raposa", "Raposa de fogo", I.BEAST, Color(0.95, 0.5, 0.15), 4, 9, 6, 3],
		["serpente", "Serpente", I.WAVE, Color(0.35, 0.65, 0.3), 5, 6, 4, 4],
		["gargula", "Gárgula", I.SKULL, Color(0.5, 0.5, 0.55), 6, 5, 3, 9],
		["unicornio", "Unicórnio", I.STAR, Color(0.85, 0.8, 0.95), 5, 8, 9, 5],
		["bruxa", "Bruxa da lua", I.MOON, Color(0.45, 0.25, 0.6), 2, 4, 10, 3],
		["goblin", "Rei goblin", I.CROWN, Color(0.4, 0.65, 0.3), 4, 5, 5, 5],
	]
	for e in cdefs:
		var c := card(e[0], e[1], 0, C, false, e[2], e[3], [], false, "")
		c.stats = {"Força": e[4], "Velocidade": e[5], "Magia": e[6], "Defesa": e[7]}
		set.cards.append(save(c, D + "creatures/" + e[0] + ".tres"))
	ResourceSaver.save(set, D + "creature_set.tres")
	print("dados gerados: %d cartas, %d ações, %d criaturas" % [lib.cards.size(), enemy.cards.size(), set.cards.size()])
	quit()


func card(id: String, name: String, cost: int, type: CardData.Type, target: bool, icon: CardArt.Icon, color: Color, effects: Array, exhaust: bool, desc: String) -> CardData:
	var c := CardData.new()
	c.id = StringName(id)
	c.display_name = name
	c.cost = cost
	c.type = type
	c.target = CardData.Target.ENEMY if target else CardData.Target.NONE
	c.art_icon = icon
	c.art_color = color
	c.effects.assign(effects)
	c.exhaust = exhaust
	c.description = desc
	return c


func save(c: Resource, path: String) -> Resource:
	ResourceSaver.save(c, path)
	return ResourceLoader.load(path, "", ResourceLoader.CACHE_MODE_REPLACE)


func dmg(n: int) -> DamageEffect:
	var e := DamageEffect.new()
	e.amount = n
	return e


func blk(n: int) -> BlockEffect:
	var e := BlockEffect.new()
	e.amount = n
	return e


func heal(n: int) -> HealEffect:
	var e := HealEffect.new()
	e.amount = n
	return e


func drw(n: int) -> DrawEffect:
	var e := DrawEffect.new()
	e.amount = n
	return e


func nrg(n: int) -> EnergyEffect:
	var e := EnergyEffect.new()
	e.amount = n
	return e
