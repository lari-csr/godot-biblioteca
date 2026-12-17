# Chest (baú)

**O que faz:** ao interagir, abre e entrega um item.

## Arquivos
- `chest.gd` + `.tscn`: `StaticBody2D` + `Interactable`.

## Como funciona
1. O jogador interage → o baú abre (troca o desenho).
2. Chama `collect(item)` no jogador.
3. O ícone do item sobe com o nome e some.
4. Emite `opened(item)` e desliga o `Interactable`.

## Para mudar
- `item`: qual `ItemData` entregar.

## Precisa de
As pastas `interactable/` e `pickup/`.
