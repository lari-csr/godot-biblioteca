# Andar (personagem e chão)

**O que faz:** o personagem anda até onde você clicou, desvia dos obstáculos e fica menor no fundo.

## Arquivos
- `walk_area.gd` (`WalkArea`): o chão onde dá para andar. Polígono desenhado no editor.
- `walk_obstacle.gd` (`WalkObstacle`): buraco no chão (mesa, caixa). Filho da `WalkArea`.
- `character.gd` (`AdventureCharacter`): o boneco. Sinal `arrived` quando chega.

## Como funciona
1. `rebuild()` encolhe o chão e aumenta os obstáculos um pouco (`margin`), para o boneco não raspar.
2. Os cantos desses polígonos viram pontos de um grafo.
3. Dois pontos se ligam se dá para ir em linha reta de um ao outro sem sair do chão.
4. `find_path()` usa A* nesse grafo e devolve o caminho.
5. Clicou fora do chão → vai para o ponto do chão mais perto.
6. A escala depende do y: `far_scale` em `far_y`, `near_scale` em `near_y`. A velocidade diminui junto.

## Para mudar
- Chão e obstáculos: edite o polígono no editor.
- Jogo sem personagem: `use_character = false` no `Adventure`.
- Perspectiva: `far_y`, `near_y`, `far_scale`, `near_scale` na `Room`.

## Precisa de
Nada.
