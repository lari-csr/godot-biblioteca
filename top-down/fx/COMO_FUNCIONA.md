# Efeitos (fx/)

## Puff (pedacinhos)

**O que faz:** pedacinhos que se espalham e somem (morte, vaso quebrando, tiro).

## Arquivos
- `float_text.gd`: `FloatText`, texto que sobe e some ("Parry!", "Furtivo!", "Fase 2!").
- `puff.gd`: um `Node2D` que se desenha sozinho e se apaga.

## Como funciona
1. Cria `pieces` direções em volta do centro.
2. Em `LIFE` segundos, os quadradinhos vão para fora, diminuem e somem.
3. Depois se apaga (`queue_free`).

## Para usar
```gdscript
Puff.spawn(get_parent(), global_position, Color.RED, 8, 16)
```
(pai, posição, cor, quantos pedaços, distância)

## Precisa de
Nada.

## FloatText
```gdscript
FloatText.spawn(get_parent(), global_position + Vector2(0, -30), "Parry!", Color.YELLOW)
```
