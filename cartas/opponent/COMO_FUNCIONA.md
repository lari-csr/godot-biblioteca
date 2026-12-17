# Oponente simples

**O que faz:** decisões do oponente. Só funções, sem estado.

## Arquivos
- `simple_opponent.gd` (`SimpleOpponent`).

## Funções
- `pick_action(ações, anterior, rng)`: sorteia a próxima ação, evitando repetir.
- `pick_card(mão, energia)`: a carta mais cara que cabe na energia.
- `pick_stat(carta, médias)`: o atributo mais forte em relação à média.
- `intent_for(carta)`: monta a intenção mostrada ("4x2", ícone de ataque).

## Precisa de
- `card/`, `effects/`.
