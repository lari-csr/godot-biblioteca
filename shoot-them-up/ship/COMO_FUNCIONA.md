# Ship (nave do jogador)

**O que faz:** move, atira, foca, morre, renasce, solta bomba, dá raspão e pega itens.

## Nós
`Ship` (Node2D, grupo `shmup_player`) → `Body` (desenho) e `Gun` (`ShipGun`).

## A cada frame
1. Lê o movimento da tela e gira para o jogo (`rotated(-global_rotation)`).
2. Foco apertado → usa `focus_speed` e desenha o ponto de colisão.
3. Prende dentro de `bounds` (menos `edge`).
4. Liga o tiro da arma e dos ajudantes enquanto `shoot` estiver apertado.
5. `bomb` → `use_bomb()`.

## Colisão
- `hit_radius` = 2,5 px. O desenho tem uns 20 px.
- `graze_radius` = 16 px: o `ShotPool` chama `graze()` quando o tiro passa perto.

## Morte e renascer
1. `take_hit()` → some, perde uma vida, um nível de tiro e um ajudante. Emite `died`.
2. Depois de `respawn_delay`, volta ao início invencível por `invincible_time`, piscando. As bombas voltam a `bombs_per_life`.
3. Sem vidas → `game_over`.

## Bomba
- Gasta uma, fica invencível por `bomb_time` e emite `bomb_used`.
- Quem apaga os tiros e dá dano é a fase.

## Itens
`collect(item, arma)` aplica o item e devolve se serviu (se não serviu, a fase dá pontos).

## Precisa de
`weapons/`, `bullets/`, `wingman/`, `items/` e as ações `move_*`, `shoot`, `focus`, `bomb`.
