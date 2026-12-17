# Jogador (tiro em arena)

**O que faz:** anda em 8 direções, mira com o mouse ou o analógico, atira segurando o botão, dá dash e pega itens.

## Arquivos
- `player.gd` + `player.tscn`: corpo, cano (`Barrel`) com a arma (`Barrel/Gun`) e `Health`.

## Como funciona
1. **Andar:** `move_toward` até `max_speed` (multiplicado por melhorias e pelo power-up de velocidade).
2. **Mirar (`_update_aim()`):**
   - analógico direito → `aim_point` fica a `stick_cursor_distance` na direção dele;
   - mouse → `aim_point` = posição do mouse.
3. **Atirar:** segurando `shoot` → `gun.try_fire(aim_dir)`. A arma cuida do intervalo e da munição.
4. **Dash:** corre rápido por `dash_time`, sem levar dano.
5. **Dano (`take_hit()`):** tira vida, empurra e pisca invencível por `invincible_time`.

## `aim_point`
É o ponto para onde o jogador mira. A câmera e o cursor leem essa variável.

## Métodos que outros chamam
| Método | Quem chama |
|---|---|
| `take_hit(dano, empurrão, ponto)` | tiros, contato e explosões |
| `collect(item)` | moedas e power-ups |
| `apply_upgrade(melhoria)` | menu de melhorias |
| `revive()` | a fase, ao recomeçar |

## Power-ups
Ficam em `powerups` (nome → segundos restantes) e acabam sozinhos.

## Para mudar
Grupos no Inspetor: Movimento, Dash, Dano, Mira, Coleta (`magnet_radius`).

## Precisa de
- Pastas `health/`, `weapons/`, `bullets/`, `pickups/`, `upgrades/`.
- Ações `move_*`, `aim_*`, `shoot`, `dash`, `reload`, `next_weapon`, `prev_weapon`, `weapon_1` a `weapon_4`.
- Camada 2; colide com 1.
