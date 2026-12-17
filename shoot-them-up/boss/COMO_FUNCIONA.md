# Chefe (BossData + BossShip + BossPart)

**O que faz:** chefe com vida dividida em fases, tempo limite e partes que quebram.

## Resources
- `BossData`: nome, `phases`, `hit_radius`, `hover_y`, pausa entre fases, pontos.
- `BossPhase`: `hp`, `time_limit`, `patterns` (do corpo), balanço, `parts_rate`, bônus.

## BossShip (nó)
- **Estados:** entra → luta → pausa entre fases → explode.
- **Em cada fase:**
  1. Troca os padrões do `BodyEmitter`.
  2. Conta `time_left`.
  3. Vida da fase zerou → `phase_ended` com bônus (+ segundos que sobraram).
  4. Tempo acabou → `phase_ended` sem bônus.
- **Depois da última fase:** `defeated` → explosões em série (`dying_blast`) → `finished`.
- **Pisca ao levar tiro:** `FlashOnHit` no `Body`.

## BossPart (nó filho)
- Vida, raio e `PatternEmitter` próprios.
- Também está no grupo `shmup_enemy`: leva tiro separado.
- Quebrou → para de atirar, escurece e emite `destroyed`.

## Na demo (`boss.tres`)
| Fase | Padrões |
|---|---|
| Abertura | leque mirado em rajada + círculo lento |
| Espiral | espiral de 4 braços + onda |
| Fúria | círculo que acelera + duas rodas que fazem curva |

As duas asas atiram mirado e ficam mais rápidas a cada fase.

## Precisa de
`patterns/`, `bullets/`, `fx/` (FlashOnHit).
