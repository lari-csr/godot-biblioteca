# LookAheadCamera (câmera que olha à frente)

**O que faz:** segue o jogador, mostra mais do lado para onde ele corre e não sai da fase.

## Arquivo
- `look_ahead_camera.gd`: script para um `Camera2D`.

## Como funciona
1. Se o alvo corre mais rápido que `min_speed` → guarda a direção (`_dir`).
2. O olhar (`_look`) anda aos poucos até `direção × look_ahead_distance`.
3. Posição = alvo + olhar + `vertical_offset`.
4. `limits_from` → os limites da câmera viram a área pintada do TileMapLayer.

## Para usar
```gdscript
$Camera.target = $Player
$Camera.limits_from = $Tiles
$Camera.snap()   # depois de renascer
```

## Para mudar
- `look_ahead_distance`: quanto olha à frente.
- `look_ahead_speed`: rapidez para virar.
- `vertical_offset`: negativo mostra mais acima.

## Precisa de
Nada.
