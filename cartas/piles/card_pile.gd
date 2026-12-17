class_name CardPile
extends RefCounted
## Uma pilha de cartas (só dados). O topo é o fim do array.

signal changed

var cards: Array[CardData] = []


func count() -> int:
	return cards.size()


func is_empty() -> bool:
	return cards.is_empty()


func add(card: CardData) -> void:
	cards.append(card)
	changed.emit()


func add_bottom(card: CardData) -> void:
	cards.push_front(card)
	changed.emit()


## Tira do topo (ou null se vazia).
func draw() -> CardData:
	if cards.is_empty():
		return null
	var c: CardData = cards.pop_back()
	changed.emit()
	return c


func remove(card: CardData) -> bool:
	var i := cards.find(card)
	if i < 0:
		return false
	cards.remove_at(i)
	changed.emit()
	return true


## Passa todas as cartas para outra pilha.
func move_all_to(other: CardPile) -> void:
	for c in cards:
		other.cards.append(c)
	cards.clear()
	changed.emit()
	other.changed.emit()


## Embaralha (Fisher-Yates) com o rng dado: mesma semente, mesma ordem.
func shuffle(rng: RandomNumberGenerator) -> void:
	for i in range(cards.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var t := cards[i]
		cards[i] = cards[j]
		cards[j] = t
	changed.emit()
