# ScreenMode (tela cheia com F11)

**O que faz:** autoload que alterna a tela cheia com F11. O jogo abre maximizado (`display/window/size/mode`).

## Como funciona
1. No `_ready`, cria a ação `toggle_fullscreen` (F11) se ela não existir no Input Map.
2. F11 → `toggle()`:
   - na janela: guarda o modo atual (maximizada ou janela) e entra em tela cheia;
   - na tela cheia: volta ao modo guardado.
3. Roda com o jogo pausado (`PROCESS_MODE_ALWAYS`).

## A resolução
O jogo é desenhado na resolução da janela (`stretch/mode = canvas_items`): maximizado ou em tela cheia, fica nítido em 1080p, 1440p ou 4K. O `viewport` do `project.godot` é só o tamanho em que as posições e o HUD foram pensados.

## Para usar
Copie a pasta e registre como autoload com o nome `ScreenMode`. Para abrir maximizado: Projeto > Configurações > Display > Window > Mode = Maximized.

## Precisa de
Nada (a ação é criada sozinha se faltar).
