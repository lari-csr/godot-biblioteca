# Efeitos e fila de efeitos

**O que faz:** o que a carta faz, em pedaços que se combinam. Uma fila roda um por vez.

## Arquivos
- `effect_data.gd` (`EffectData`): base. `amount`, `who` (alvo ou si mesmo).
- `damage_effect.gd`, `block_effect.gd`, `heal_effect.gd`, `draw_effect.gd`, `energy_effect.gd`.
- `effect_context.gd` (`EffectContext`): quem jogou (`source`), em quem (`target`), o jogo (`game`).
- `effect_queue.gd` (`EffectQueue`): a fila.

## Como funciona
1. A carta tem uma lista de efeitos. Ex.: "Mordida vampírica" = dano 7 + cura 4.
2. `queue.push_card(carta, contexto)` põe todos na fila.
3. A fila roda um: `apply()` faz o efeito e devolve quanto tempo esperar (animação).
4. Espera, roda o próximo. Fila vazia → sinal `emptied`.
5. `who = AUTO`: dano vai no alvo; escudo, cura, comprar e energia vão em quem jogou.

## Efeito novo
Crie um script que estende `EffectData` e escreva `apply()` e `describe()`.

## Precisa de
- O alvo precisa ter `take_damage(n)`, `heal(n)` e `add_block(n)` (o `Fighter` tem).
- O `game` precisa ter `draw_cards(n)` e `gain_energy(n)`.
