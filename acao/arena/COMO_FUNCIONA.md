# Arena

**O que faz:** desenha o chão e cria as paredes e os pilares, com colisão.

## Arquivo
- `arena.gd`: um `Node2D` com `@tool` (aparece no editor).

## Como funciona
1. Paredes nas 4 bordas, com espessura `wall`.
2. Pilares = a lista `pillars` (retângulos).
3. Para cada retângulo, cria uma colisão num `StaticBody2D` (camada 1).
4. Desenha o chão em grade e as paredes com topo claro e frente escura (dá ideia de altura).

## Para usar
- `inner_rect()`: a área andável (usada para sortear onde os inimigos surgem).

## Para mudar
- `size`, `wall`, `pillars`, cores.

## Precisa de
Nada.
