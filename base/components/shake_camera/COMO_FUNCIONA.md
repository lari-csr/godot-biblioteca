# ShakeCamera (câmera que segue e treme)

**O que faz:** segue um alvo com suavidade e treme quando você manda.

## Arquivo
- `shake_camera.gd`: um `Camera2D` com o script.

## Como funciona
1. A cada frame → anda um pouco em direção ao `target` (`lerp`).
2. `look_ahead` → desloca a câmera para o lado em que o alvo está andando.
3. `shake(0.5)` → soma "trauma" (de 0 a 1).
4. O trauma cai com o tempo (`decay`). O tremor usa trauma², então um tremor forte some rápido.
5. O tremor usa ruído (`FastNoiseLite`), que é mais suave que números ao acaso.

## Para usar
```gdscript
$Camera.target = $Player
$Camera.shake(0.7)          # ao levar dano
$Camera.snap_to_target()    # depois de teleportar
```

## Para mudar
- `follow_speed`: maior = segue mais rápido; 0 = gruda no alvo.
- `max_offset`, `max_roll`: força do tremor.

## Precisa de
Nada. Copie a pasta.
