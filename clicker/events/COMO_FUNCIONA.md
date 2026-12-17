# events — combo e bônus aleatório

## O que faz
- `ComboCounter`: cliques rápidos seguidos aumentam o valor do clique.
- `BonusSpawner`: uma estrela aparece em lugar aleatório; clicada, dá um bônus.

## Arquivos
- `combo_counter.gd` — contador de combo.
- `bonus_kind.gd` — Resource de tipo de bônus (multiplicador, duração, ganho na hora).
- `bonus_spawner.gd` — sorteia quando e onde aparece.
- `bonus_item.gd` — a estrela (pisca, flutua, some).

## Como funciona
1. Combo: cada clique chama `register()`. Ficou mais de `window` segundos sem clicar? Zera.
2. A partir de `min_clicks`, cada clique soma `bonus_per_click`, até `max_bonus`.
3. Bônus: espera um tempo sorteado entre `min_interval` e `max_interval`.
4. Cria a estrela num ponto aleatório. Sorteia o tipo pelo `weight`.
5. Clicou: sinal `collected(tipo, posição)`. Não clicou: `missed`.
6. A cena aplica: `economy.add_buff()` ou ganho na hora.

## Para mudar
- Tipos de bônus: `.tres` em `data/bonuses/`.
- Tempos e combo: Inspector.

## Precisa de
- `numbers/` (só para o texto do bônus).
