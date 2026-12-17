# items — itens

## O que faz
- Itens em Resource (nome, ícone, tipo, raridade, preço, atributos, se empilha).
- Atributos sorteados numa faixa, uso de consumíveis, itens no chão e tabela de chances.

## Arquivos
- `item_data.gd` — Resource do item (tipos, espaços, raridades e cores).
- `item_stack.gd` — item "de verdade": quantidade + atributos sorteados.
- `item_icon.gd` — desenha o ícone com formas.
- `item_use.gd` — usa um consumível (cura, mana, status, antídoto).
- `item_amount.gd` — item + quantidade (receitas, recompensas).
- `loot_entry.gd`, `loot_table.gd` — o que um inimigo solta.
- `pickup.gd` — item solto no chão.

## Como funciona
1. `ItemStack.create(item)` sorteia cada atributo entre o mínimo e o máximo de `stat_ranges`.
2. Itens com atributos nunca empilham (cada um é único).
3. `LootTable.roll()` sorteia cada linha sozinha pela `chance`.
4. O `Pickup` chama `receive_item(stack)` em quem encosta. O retorno é a sobra.

## Para mudar
- Itens: `data/items/*.tres`.
- Chances de cada inimigo: `data/loot/*.tres`.

## Precisa de
- `stats/`.
- Camadas: o Pickup fica na 4 (interação) e enxerga a 2 (jogador).
