# FloorButton (botão de chão)

**O que faz:** fica apertado enquanto o jogador ou uma caixa está em cima.

## Arquivos
- `floor_button.gd` + `.tscn`: uma `Area2D`.

## Como funciona
1. A cada frame, vê se tem alguém em cima (`has_overlapping_bodies()`).
2. Mudou? → troca o desenho e emite `pressed_changed(apertado)`.

## Para usar
Ligue na porta:
```gdscript
$Botao.pressed_changed.connect($Porta.set_open)
```

## Para mudar
- `stay_pressed`: depois de apertado uma vez, não solta mais.

## Precisa de
Máscara 2 (jogador) e 4 (caixa).
