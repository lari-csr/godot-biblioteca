# Vida e dano

Três componentes, usados pelo jogador e pelo inimigo.

## `Health` (Node)
- `take_damage(n, origem)`: devolve true se o dano entrou. Depois de um golpe, ignora outros por `invulnerable_time`.
- `heal(n)`, `reset()`, `is_dead()`.
- Sinais `changed(atual, máx)`, `damaged`, `died`.

## `Hitbox` (Area3D, quem bate)
- `activate()` liga o `monitoring` por `active_time`. Cada `Hurtbox` é atingida uma vez por golpe.
- `ignore` = a própria Hurtbox; `damage`, `knockback`.
- `push_direction(pos)`: para onde empurrar quem apanhou.

## `Hurtbox` (Area3D, quem apanha)
- `receive(hitbox)` → `health.take_damage` → sinal `hurt(dano, hitbox)`. Quem escuta aplica o empurrão.

## Camadas
| Área | Camada | Máscara |
|---|---|---|
| Hurtbox do jogador | 5 | nenhuma |
| Hurtbox do inimigo | 6 | nenhuma |
| Hitbox do jogador | nenhuma | 6 |
| Hitbox do inimigo | nenhuma | 5 |

## Precisa de
Nada.
