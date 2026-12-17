# Demos

## Batalha (`battle/`)
- Você contra a "Fera da caverna". Começa com 5 cartas e 3 de energia por turno.
- Turno do jogador: escudo zera → energia enche → compra 5 → joga → descarta a mão.
- Turno do inimigo: escudo zera → faz a ação mostrada → escolhe a próxima.
- Usa o baralho salvo em "Montar baralho" (se houver). Senão, `data/starter_deck.tres`.
- F1: escolher qualquer carta para comprar (debug).

## Comparar atributos (`compare/`)
- 16 criaturas divididas entre você e o oponente.
- Quem escolhe diz o atributo. Maior vence e leva as duas cartas. Empate → monte do empate (vai para quem vencer a próxima).
- A vez de escolher alterna. Acaba quando alguém fica sem cartas (ou em `max_rounds`).

## Montar baralho (`deck_builder/`)
- Coleção à esquerda, baralho à direita. Limites: `max_size`, `min_size`, `max_copies`.
- Salvar grava em `user://deck.cfg`.

## Dados (`data/`)
- `cards/`: 15 cartas de batalha. `enemy/`: ações do inimigo. `creatures/`: 16 criaturas.
- Gerados por `tools/build_data.gd`. Rodar de novo **sobrescreve** o que foi editado.
