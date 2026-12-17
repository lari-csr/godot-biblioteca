# Menus

**O que faz:** menu inicial e menu de pausa, montados em código.

## Arquivos
- `menu_ui.gd` (`MenuUI`): painel, botão e texto (funções estáticas).
- `main_menu.gd` + `main_menu.tscn`: novo jogo, continuar, apagar save, sair.
- `pause_menu.gd` (`PauseMenu`): continuar, salvar, carregar, menu inicial.

## Como funciona
1. **Inicial:** "Continuar" só liga se `SaveGame.has_save()`. O foco começa num botão (controle funciona).
2. **Pausa:** Esc / Start (ação `pause`):
   - `get_tree().paused = true`;
   - o menu roda com `PROCESS_MODE_ALWAYS`;
   - solta o mouse e devolve como estava ao fechar.
3. A pausa não salva sozinha: emite `save_requested` e `load_requested`. A fase faz o trabalho.
4. `has_save_check`: a fase passa `SaveGame.has_save` (o menu não conhece o autoload).

## Para mudar
- `game_scene` (inicial), `main_menu_scene` (pausa).
- Cores e tamanhos em `menu_ui.gd`.

## Precisa de
- Ação `pause`. O menu inicial usa os autoloads `Sfx` e `SaveGame`.
