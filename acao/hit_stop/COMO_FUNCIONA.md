# HitStop (congelar no golpe)

**O que faz:** congela o jogo por um instante quando algo acerta. Dá peso aos tiros.

## Arquivo
- `hit_stop.gd`: um `Node`.

## Como funciona
1. `stop(0.05)` → `Engine.time_scale = slow_scale` (quase parado).
2. Espera com um timer que **ignora** o `time_scale`.
3. Volta o `time_scale` para 1.
4. Só a última parada pedida volta a velocidade (contador `_count`).

## Diferença do top-down
`min_interval`: armas rápidas (metralhadora) não ficam travando o jogo a cada tiro.
- `stop(tempo, true)` ignora esse intervalo (morte, dano no jogador).

## Precisa de
Nada.
