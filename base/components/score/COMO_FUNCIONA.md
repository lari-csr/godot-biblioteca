# Score (placar)

**O que faz:** soma pontos e avisa quando mudam.

## Arquivo
- `score.gd`: um `Node` com o script.

## Como funciona
1. `add(10)` → soma em `score`.
2. Toda mudança emite `changed(score)`.
3. O placar nunca fica negativo.

## Para usar
```gdscript
$Score.changed.connect(hud.set_score)
$Score.add(10)
$Score.reset()
```

## Para mudar
- `start_score`: com quantos pontos começa.

## Precisa de
Nada. O recorde fica no autoload `Save` (a fase é quem salva).
