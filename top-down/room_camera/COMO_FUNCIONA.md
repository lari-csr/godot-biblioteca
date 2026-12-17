# RoomCamera (câmera de salas)

**O que faz:** segue o jogador sem mostrar fora da sala, desliza na troca de sala e treme.

## Arquivo
- `room_camera.gd`: script para um `Camera2D`.

## Como funciona
1. A cada frame → `clamp_to_room()` prende a posição dentro de `room_rect`.
2. Sala menor que a tela → centraliza nela.
3. `move_to_room(rect, foco)` → desliza com Tween até a sala nova. Funciona com o jogo pausado.
4. `shake(força)` → treme e o tremor diminui com `shake_decay`.

## Para usar
```gdscript
$Camera.snap_to_room(sala.rect())          # no começo
await $Camera.move_to_room(nova.rect(), pos)  # na troca
$Camera.shake(3.0)
```

## Para mudar
- `transition_time`: tempo do deslize.
- `shake_enabled`, `shake_decay`.

## Precisa de
Nada.
