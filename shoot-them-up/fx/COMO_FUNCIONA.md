# Efeitos (sensação)

Quatro arquivos independentes. Copie só o que precisar.

## Explosions (`explosions.gd`)
- Partículas, anéis e textos de pontos, todos num `_draw` só (sem nós).
- `explode(pos, tamanho, cor)`, `spark()`, `ring()`, `text()`.
- O texto desfaz a rotação do pai, então fica em pé na rolagem horizontal.

## ScreenShaker (`screen_shaker.gd`)
- `shake(força)`: sacode o `target` em volta da posição de descanso.
- A força cai com o tempo. O deslocamento é a força ao quadrado: tremor forte some rápido.
- Usa tempo real: continua tremendo na câmera lenta.

## SlowMotion (`slow_motion.gd`)
- `play(escala, segundos)`: baixa o `Engine.time_scale` e volta sozinho.
- Conta em tempo real (não fica preso na própria lentidão).

## FlashOnHit (`flash_on_hit.gd` + `flash.gdshader`)
- `flash()`: o `target` e os filhos ficam brancos por `duration`.
- Põe um shader no `target`; os filhos usam o material do pai.
- Filho com material próprio (outra parte que pisca sozinha) fica de fora.

## Precisa de
Nada.
