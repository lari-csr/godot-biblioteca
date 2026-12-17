# Plataforma que cai

**O que faz:** treme quando você pisa, cai e reaparece depois de um tempo.

## Arquivos
- `falling_platform.gd` + `.tscn`: um `AnimatableBody2D` com uma área `Detector` em cima.

## Fases (`Phase`)
1. **IDLE**: parada. O `Detector` percebe alguém pisando por cima.
2. **SHAKING**: treme por `shake_time`.
3. **FALLING**: cai com gravidade e emite `fell`.
4. **GONE**: some, volta para o lugar e espera `respawn_time`.
5. Reaparece com fade e emite `respawned`.

## Para mudar
- `shake_time`: tempo de aviso antes de cair.
- `respawn_time`: tempo para voltar.
- `size`: tamanho.

## Precisa de
O jogador na camada 2.
