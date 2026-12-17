# Chefe

**O que faz:** chefe de 3 fases que leva dano quando pisam na cabeça.

## Estados (enum + `match`)
| Estado | O que faz |
|---|---|
| SLEEP | parado até o jogador chegar a `wake_range` → `woke` |
| WALK | anda até o jogador por um tempo (mais rápido e mais curto a cada fase) |
| WINDUP | para e treme por `windup_time` (aviso) → `warned` |
| JUMP | pula na direção do jogador; ao pousar → `slammed` (fase 3: duas ondas no chão) |
| HURT | levou pisão: pisca, não machuca nem leva dano |
| DEAD | achata, some → `defeated` |

## Fases
- `phase_at = [4, 2]`: com 4 de vida entra na fase 2; com 2, na fase 3.
- **Fase 1:** só pula.
- **Fases 2 e 3:**
  - sorteiam pulo ou tiro;
  - o tiro é um leque de `shots[fase]` projéteis.
- **Fase 3:** mais rápido e com ondas ao pousar.

## Dano
- Jogador caindo, com os pés vindo de cima do topo (`height` − `stomp_margin`):
  - `take_hit()`;
  - `bounce()` no jogador.
- De lado → `die()` no jogador.
- `reset()` volta tudo ao começo. A fase chama quando o jogador morre.

## Sinais
`woke`, `health_changed`, `phase_changed`, `hurt`, `warned`, `fired`, `slammed`, `defeated`.

## Precisa de
- `projectile/`;
- `target` (o jogador);
- camada 4; máscara 1 (atravessa a plataforma vazada).
