# HitStop (congelar no golpe)

**O que faz:** congela o jogo por um instante quando um golpe acerta. Dá sensação de peso.

## Arquivo
- `hit_stop.gd`: um `Node`.

## Como funciona
1. `stop(0.07)` → `Engine.time_scale = slow_scale` (quase parado).
2. Espera com um timer que **ignora** o `time_scale`. Sem isso, o timer também congelaria.
3. Volta o `time_scale` para 1.
4. Se dois golpes chegarem juntos, só o último volta a velocidade (contador `_count`).

## Para usar
```gdscript
player.hit_landed.connect(func(): $HitStop.stop(0.07))
```

## Para mudar
- `slow_scale`: 0 = parado total.
- `enabled`: liga e desliga.

## Precisa de
Nada.
