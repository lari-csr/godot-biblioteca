class_name DeckPiles
extends RefCounted
## Baralho (compra), descarte e removidas do jogo.
## Quando o baralho acaba, o descarte é embaralhado de volta.

## O descarte voltou para o baralho embaralhado.
signal reshuffled

var draw_pile := CardPile.new()
var discard := CardPile.new()
var exhausted := CardPile.new()
var rng := RandomNumberGenerator.new()


## seed_value 0 = ordem diferente a cada vez.
func _init(cards: Array[CardData] = [], seed_value: int = 0) -> void:
	if seed_value != 0:
		rng.seed = seed_value
	else:
		rng.randomize()
	for c in cards:
		draw_pile.cards.append(c)
	draw_pile.shuffle(rng)


## Compra uma carta. Baralho vazio: embaralha o descarte de volta.
func draw_card() -> CardData:
	if draw_pile.is_empty():
		if discard.is_empty():
			return null
		discard.move_all_to(draw_pile)
		draw_pile.shuffle(rng)
		reshuffled.emit()
	return draw_pile.draw()


func discard_card(card: CardData) -> void:
	discard.add(card)


func exhaust_card(card: CardData) -> void:
	exhausted.add(card)


func total() -> int:
	return draw_pile.count() + discard.count() + exhausted.count()
