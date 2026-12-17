# LootDrop (soltar item)

**O que faz:** sorteia e solta um item quando algo morre ou quebra.

## Arquivo
- `loot_drop.gd`: um `Node`. Ponha como filho do inimigo ou do vaso.

## Como funciona
1. `drop(posição, pai)` → sorteia um número.
2. Passou na `chance` → escolhe um item de `items` ao acaso.
3. Cria o `pickup_scene` com esse item e chama `pop()`.

## Para usar
```gdscript
$LootDrop.drop(global_position, get_parent())
```

## Para mudar
- `items`: lista dos itens possíveis.
- `chance`: 0.7 = 70% de soltar algo.

## Precisa de
A pasta `pickup/`.
