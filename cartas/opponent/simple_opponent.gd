class_name SimpleOpponent
extends RefCounted
## Decisões simples do oponente. Só funções, sem estado.


## Escolhe a próxima ação de uma lista. Evita repetir a anterior quando dá.
static func pick_action(actions: Array[CardData], last: CardData, rng: RandomNumberGenerator) -> CardData:
	if actions.is_empty():
		return null
	var options: Array[CardData] = []
	for a in actions:
		if a != last:
			options.append(a)
	if options.is_empty():
		options = actions
	return options[rng.randi_range(0, options.size() - 1)]


## Da mão, a carta mais cara que cabe na energia (ou null).
static func pick_card(hand: Array[CardData], energy: int) -> CardData:
	var best: CardData = null
	for c in hand:
		if c.cost <= energy and (best == null or c.cost > best.cost):
			best = c
	return best


## Atributo mais forte da carta, comparado com a média de cada atributo.
## averages: {"Força": 5.5, ...}. Sem médias: o maior valor.
static func pick_stat(card: CardData, averages: Dictionary = {}) -> String:
	var best := ""
	var best_score := -INF
	for key in card.stats:
		var v := float(card.stats[key])
		var score := v / maxf(float(averages.get(key, 1.0)), 0.01) if not averages.is_empty() else v
		if score > best_score:
			best_score = score
			best = key
	return best


## Intenção para mostrar: soma os efeitos da carta.
static func intent_for(card: CardData) -> Dictionary:
	if not card or card.effects.is_empty():
		return {}
	var first := card.effects[0].intent()
	var total := 0
	var hits := 0
	for e in card.effects:
		var i := e.intent()
		if i.get("icon") == first.get("icon"):
			total += int(i.get("value", 0))
			hits += 1
	var value := str(total)
	if first.get("icon") == "attack" and hits > 1:
		value = "%dx%d" % [int(first.value), hits]
	return {"icon": first.get("icon", "buff"), "value": value, "text": card.display_name}
