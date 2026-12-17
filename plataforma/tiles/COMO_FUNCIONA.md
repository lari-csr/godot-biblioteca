# Tiles

**O que faz:** o desenho e o TileSet do chão da fase.

## Arquivos
- `tiles.png`: a imagem, gerada por `tools/gen_tiles.gd`.
- `tileset.tres`: o TileSet, gerado por `tools/build_tileset.gd`.

## Tipos de tile
| Tile | Colisão |
|---|---|
| Chão e pedra | camada 1 (sólido) |
| Tábua vazada | camada 3, só por cima (one-way) |

## Por que a tábua fica numa camada separada?
Para descer, o jogador desliga a camada 3 da própria máscara por um instante.
Assim, ele atravessa só as tábuas, e não o chão.

## Para usar
Crie um `TileMapLayer`, escolha `tileset.tres` e pinte.

## Precisa de
Nada.
