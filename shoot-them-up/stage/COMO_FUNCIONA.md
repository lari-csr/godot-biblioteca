# Roteiro da fase (StageScript + StageDirector)

**O que faz:** uma linha do tempo que diz quando e onde cada formação entra. No fim, o chefe.

## Resources
- `StageScript`: `events` (lista), `boss_time`, `boss_scene`.
- `StageEvent`: `time`, `formation`, `across` (0 a 1, de um lado ao outro), `mirror`, `drop` (item do último).
- `Formation`: `enemy`, `path` (cena com um Path2D), `count`, `delay` (fila indiana), `offset_step` (lado a lado, em V...).

## Caminhos (`paths/`)
- Cenas com um `Path2D`. O ponto (0, 0) é onde a formação entra, no alto da tela.
- Edite a curva no editor. `mirror` vira o caminho do outro lado (escala x = -1).
- Sem caminho = torreta (presa ao chão).

## StageDirector (nó)
1. Conta o tempo. Chegou a hora de um evento:
   - cria o Path2D no ponto de entrada;
   - agenda um inimigo a cada `delay`.
2. Cria cada inimigo, passa os dados e emite `enemy_spawned` (a fase liga os sinais).
3. O caminho some quando o último inimigo dele sai.
4. `boss_time` → `boss_reached(cena)`.
5. `skip_to_boss()`: debug.

## Editar a fase
Abra `demo_stage_script.tres` no Inspector e mude os eventos (ou o gerador `tools/build_scenes.gd`, função `make_stage`).

## Precisa de
`enemies/`, `playfield/`, `bullets/`.
