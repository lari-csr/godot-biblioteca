# Baralho

**O que faz:** lista de cartas e o baralho salvo.

## Arquivos
- `deck_data.gd` (`DeckData`): lista de cartas em Resource (baralho inicial, ações do inimigo).
- `saved_deck.gd` (`SavedDeck`): `save(cartas)`, `load_cards()`, `exists()`, `delete()`.

## Como funciona
1. Salva os caminhos dos `.tres` num `ConfigFile` (`user://deck.cfg`).
2. Ao carregar, ignora cartas que não existem mais.

## Precisa de
- `card/`. As cartas precisam ser `.tres` salvos em arquivo.
