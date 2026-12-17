# Pilhas

**O que faz:** baralho, descarte e removidas, com contador e tela para ver as cartas.

## Arquivos
- `card_pile.gd` (`CardPile`): uma pilha (só dados). `draw`, `add`, `add_bottom`, `shuffle`.
- `deck_piles.gd` (`DeckPiles`): as três pilhas juntas.
- `pile_view.gd` (`PileView`): desenho da pilha com contador. Clicável.
- `pile_browser.gd` (`PileBrowser`): tela por cima com as cartas em grade (ver ou escolher).

## Como funciona
1. `DeckPiles.new(cartas, semente)` embaralha. Mesma semente → mesma ordem (bom para testes).
2. `draw_card()`: baralho vazio → o descarte volta embaralhado e sai o sinal `reshuffled`.
3. `PileView` redesenha sozinha quando a pilha muda (com um pulinho no contador).
4. `PileBrowser.open(título, cartas, pick)`: com `pick = true`, clicar escolhe a carta.

## Precisa de
- `card/`.
- Input Map: `nav_*`, `confirm`, `cancel`, `view_discard`.
