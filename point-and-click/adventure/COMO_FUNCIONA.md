# Aventura (o controlador)

**O que faz:** liga tudo. Carrega salas, lê cliques, roda ações, cuida do inventário, close, diário e save.

## Arquivos
- `adventure.gd` (`Adventure`): nó raiz da cena do jogo. Cria a interface sozinho.

## Como funciona
1. Carrega `start_room` (ou a sala do save, se o menu pediu "Continuar").
2. Mouse mexe → acha o hotspot embaixo → cursor e contorno.
3. Clique → o boneco anda até o hotspot → ao chegar (`arrived`), roda a ação.
4. `run(ação)` faz, nesta ordem: texto, variáveis, tira item, dá item (voando), diário, close, salva, fim ou troca de sala.
5. Variável mudou → a sala atual faz `refresh` (objetos somem/aparecem).
6. Troca de sala: escurece, carrega, clareia.
7. Esc: fecha diário → fecha close → solta item → menu.

## Teclas
- F1: mostra todas as áreas clicáveis e o chão.
- J: diário. Esc: voltar.

## Para mudar
- `use_character`: liga/desliga o personagem.
- `recipes`: combinações de itens.
- `wrong_combine_text`, `fade_time`, `save_path`, `menu_scene`.

## Precisa de
- Todas as pastas: `walk/`, `hotspot/`, `room/`, `inventory/`, `world_state/`, `cursor/`, `ui/`.
- Input Map: `back`, `journal`, `debug_areas`.
