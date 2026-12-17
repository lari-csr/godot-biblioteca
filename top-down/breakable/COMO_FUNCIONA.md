# Breakable (vaso e mato)

**O que faz:** quebra com um golpe e pode soltar um item.

## Arquivos
- `breakable.gd`: um script para os dois.
- `pot.tscn` (vaso), `bush.tscn` (mato).

## Como funciona
1. A `Hurtbox` filha leva um golpe → `destroy()`.
2. Solta pedacinhos (`Puff`) da cor `piece_color`.
3. O `LootDrop` filho sorteia um item.
4. Emite `broken` e some.

## Para mudar
- `piece_color`: cor dos pedaços.
- Os itens e a chance ficam no nó `LootDrop` dentro da cena.

## Precisa de
As pastas `hitbox/`, `loot/`, `pickup/` e `fx/`.
