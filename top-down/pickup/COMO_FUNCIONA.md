# Pickup (itens no chão)

**O que faz:** um item no chão que o jogador pega encostando.

## Arquivos
- `item_data.gd`: dados do item (tipo, nome, quantidade, cor).
- `items/`: moeda, coração e chave (`.tres`).
- `pickup.gd` + `.tscn`: o item no chão.
- `item_icon.gd`: desenha o ícone (também é usado pelo HUD).

## Como funciona
1. O item flutua para cima e para baixo.
2. Alguém encosta → tem `collect(item)`? → chama.
3. `collect` devolveu `true` → o item some.
4. `pop()` → animação de "saltar" (quando cai de inimigo ou vaso). Espera um pouco antes de poder ser pego.

## Tipos (`Kind`)
| Tipo | O que o jogador faz |
|---|---|
| COIN | soma moedas |
| HEART | cura |
| KEY | soma chaves |

## Item novo
Duplique um `.tres` de `items/` e mude cor e quantidade.

## Precisa de
Quem pega precisa ter `collect(item) -> bool`. A máscara é a camada 2 (jogador).
