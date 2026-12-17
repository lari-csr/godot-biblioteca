# AimCamera (câmera que olha para a mira)

**O que faz:** segue o jogador e se adianta um pouco para onde ele mira.

## Arquivo
- `aim_camera.gd`: script para um `Camera2D`.

## Como funciona
1. Destino = jogador + parte do caminho até o `aim_point` (`look_ahead`, até `max_look_ahead`).
2. Anda suave até o destino (`follow_speed`).
3. Usa o tempo **real**: a câmera não congela durante o hit stop.
4. `shake(força)` → treme e o tremor diminui com `shake_decay`.

## Para usar
```gdscript
$Camera.target = $Player
$Camera.shake(3.0)
```

## Para mudar
- `look_ahead`: 0.25 = anda um quarto do caminho até a mira.
- `max_shake`: tremor máximo.

## Precisa de
Um alvo com a variável `aim_point`.
