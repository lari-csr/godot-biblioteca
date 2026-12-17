# map — grade, rotas do labirinto e base

## O que faz
- Diz onde pode construir e onde o inimigo anda (pelos tiles).
- Modo labirinto: acha a rota com `AStarGrid2D` e impede fechar a passagem.
- Base com vidas.

## Arquivos
- `build_grid.gd` — `BuildGrid`: lê o `TileMapLayer` e guarda as células ocupadas.
- `maze_router.gd` — `MazeRouter`: rota pela grade (`route`, `would_block`).
- `base.gd` — `Base`: vidas, dano e estrelas.
- `tiles.tres` — `TileSet` com 4 tiles (grama, terra, pedra, água). A textura é gerada pelo `tools/build_data.gd`.

## Como funciona
1. Cada tile tem 2 dados: `buildable` (pode construir) e `walkable` (inimigo anda).

   | Tile | Constrói | Anda |
   |---|---|---|
   | grama | sim | sim |
   | terra (caminho) | não | sim |
   | pedra, água | não | não |

2. `BuildGrid.occupy(célula, torre)` marca a célula e avisa `changed`.
3. `MazeRouter` ouve `changed` e marca a célula como sólida no `AStarGrid2D`.
4. `would_block(célula, entradas, destino)`: testa a célula como sólida.
   - Se alguma entrada perde a rota até a base, retorna `true`.
5. `Base.take(n)` tira vidas. `stars()` dá 3, 2 ou 1 estrela pela fração das vidas.

## Para mudar
- Pintar o mapa: abra a fase (`game/level_*.tscn`) e use o `TileMapLayer` "Ground".
- Diagonal no labirinto: `diagonal` no `MazeRouter`.
- Vidas: `max_lives` na `Base` da fase.

## Precisa de
- Um `TileMapLayer` com as camadas de dados `buildable` e `walkable` (bool).
- `MazeRouter` precisa de um `BuildGrid`.
