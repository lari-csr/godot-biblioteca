# Tiles

**O que faz:** o desenho e o TileSet do chão, das paredes e da decoração.

## Arquivos
- `tiles.png`: gerado por `tools/gen_tiles.gd`.
- `tileset.tres`: gerado por `tools/build_tileset.gd`.

## O que o TileSet tem
- **Física na camada 1:** as paredes bloqueiam.
- **Oclusão:** as paredes fazem sombra com as luzes.
- **Coluna e árvore:** tiles de 16x32 com a origem na base. Assim, a ordenação por Y funciona e o jogador passa atrás delas.

## Para usar
Crie um `TileMapLayer` com `tileset.tres`. Para passar atrás das colunas, ligue `y_sort_enabled` no pai e na camada.

## Precisa de
Nada.
