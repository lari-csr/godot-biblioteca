# game — a demo

## O que faz
- Menu com as duas fases de teste:
  - **Fase 1:** caminho fixo com 2 entradas;
  - **Fase 2:** labirinto.
- Monta o jogo em volta da fase e liga tudo por sinais.
- Velocidade 1x/2x/3x, pausa que deixa construir, vitória, derrota e estrelas.
- Teclas de debug.

## Arquivos
- `main.tscn` / `main.gd` — menu e jogo.
- `level_map.gd` — `LevelMap`: a fase (mapa e dados).
- `level_1.tscn`, `level_2.tscn` — as fases (geradas pelo `tools/build_data.gd`).

## Como funciona
1. A fase só tem mapa e dados:
   - `Ground` (TileMapLayer);
   - `Paths` (Path2D) ou `Spawns` (Marker2D);
   - `Base`;
   - no Inspector: `maze_mode`, `waves`, `start_money`.
2. `main.gd` cria em volta:
   - `BuildGrid`, `MazeRouter` (só no labirinto), `Wallet`;
   - `WaveSpawner`, `Builder`, câmera com tremor e interface.
3. Rotas dos inimigos:
   - caminho fixo: pontos do `Path2D`;
   - labirinto: `MazeRouter.route()`, recalculada quando uma torre muda a grade;
   - voador: linha reta até a base.
4. Pausa: `Engine.time_scale = 0`. A construção usa o mouse, então continua funcionando.
5. Fim:
   - vitória: soltou a última onda e não sobrou inimigo;
   - derrota: vidas = 0;
   - estrelas: ≥ 80% das vidas = 3, ≥ 40% = 2, senão 1.

## Para mudar
- Nova fase:
  1. Duplique um `level_*.tscn` e mude o mapa e os caminhos.
  2. Ponha a fase na lista `levels` do `Main`.
- Liga ou desliga o labirinto: `maze_mode` na fase.
- Dinheiro do debug e limites das estrelas: Inspector do `Main`.
- Os caminhos pintam a terra sozinhos (`paint_paths`).

## Precisa de
- Todas as pastas. Autoload `Sfx`. As ações do Input Map.
