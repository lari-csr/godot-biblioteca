# Puzzle

Menu com 8 minijogos de puzzle. Godot 4.7, GDScript tipado, só formas simples.

Rode o projeto e escolha um puzzle no menu.

## O que tem
| Pasta | Puzzle | Fases |
|---|---|---|
| `memory/` | Memória (pares) | 4, em Resource |
| `sequence/` | Sequência (estilo Genius) | 3, em Resource |
| `lights/` | Luzes (apagar todas) | 5, em texto |
| `sokoban/` | Caixas (estilo Sokoban) | 4, em texto |
| `sliding/` | Deslizar (quebra-cabeça de 15) | 4, em texto |
| `pipes/` | Canos (+ gerador aleatório) | 5, em texto |
| `match3/` | Combinar 3 | 3, em texto |
| `jigsaw/` | Encaixe (arrastar) | 3, em texto |

Cada pasta tem um **`COMO_FUNCIONA.md`** curto, que explica o código daquele puzzle.
A base comum está explicada em `common/COMO_FUNCIONA.md`.

Todos os puzzles têm:
- seleção de fases, com fases liberadas aos poucos e progresso salvo;
- contador de movimentos e de tempo, e até 3 estrelas;
- dica, vitória com confete e botão "próxima fase";
- peças que deslizam e giram com Tween, e tremem em jogada inválida;
- sons (gerados no código).

Desfazer e refazer existem em Luzes, Caixas, Deslizar, Canos e Encaixe.

## Controles
| Ação | Teclado | Controle |
|---|---|---|
| Mover / escolher | setas ou WASD | direcional / analógico |
| Confirmar | Enter / Espaço | A |
| Girar para trás (Canos) | Q ou botão direito do mouse | X |
| Desfazer / refazer | Ctrl+Z / Ctrl+Y | LB / RB |
| Reiniciar | R | Y |
| Dica | H | Back |
| Voltar | Esc | B / Start |
| Pular fase (debug) | F1 | — |

O mouse funciona em tudo.

## Criar fases
- **Em texto:** edite o `levels.txt` da pasta. O formato está no topo de cada arquivo.
  ```
  = Nome da fase
  stars: 10 14
  hint: texto da dica
  #@$.#
  ```
- **Em Resource** (Memória e Sequência): duplique um `.tres` de `levels/` e edite no Inspetor.
  Depois, adicione-o na lista `levels` do `info.tres` da pasta.

## Como funciona

Resumo. Detalhes no `COMO_FUNCIONA.md` de cada pasta (a base comum está em `common/`).

### Base de todo puzzle (`common/`)
- **Nós:**
  - `puzzle_shell.gd` (`common/shell/`, sem `class_name`): a tela em volta, com HUD, botões, painel de vitória e confete.
  - O puzzle fica dentro dela e estende `PuzzleBase` (`Node2D`).
- **Sinais do puzzle:** `moves_changed`, `solved`, `failed`, `sound_requested`, `status_changed`.
- **Ajudantes:**
  - `Grid`: célula ↔ posição.
  - `GridCursor`: seleção por teclado, controle e mouse; sinais `activated`, `alt_activated`, `moved`.
  - `UndoHistory`: desfazer e refazer.
  - `LevelText`: lê o `levels.txt`.
  - `TweenFx`: deslizar, girar, tremer.
- **Ordem de uma partida:**
  1. O shell chama `start(fase, área)` → o puzzle monta tudo em `_setup()`.
  2. Antes de cada jogada → `record()` guarda `get_state()` para o Ctrl+Z.
  3. Depois → `add_move()` → `moves_changed` → o shell atualiza o HUD.
  4. Para tocar som → `sound("nome")` → `sound_requested` → o shell chama `Sfx`.
  5. Venceu → `win()` → `solved` → o shell calcula as estrelas → `Progress.complete()` → confete.
  6. Perdeu → `fail("motivo")` → `failed`.

### Autoloads (`autoloads/`, só o menu e o shell usam)
- **Router:** `open_menu()`, `open_levels(info)` e `play(info, fase)` trocam de tela.
- **Progress:**
  - `complete()` salva estrelas e melhor marca em `user://progress.cfg` e libera a próxima fase;
  - `is_unlocked()` diz se a fase está liberada.
- **Sfx:** sons gerados no código.

### Cada puzzle, em uma linha
| Pasta | Estado | O que acontece na jogada | Dica / estrelas |
|---|---|---|---|
| `memory/` | cartas (`CardData`) | `_flip()` → 2 abertas → `_check_pair()` | — |
| `sequence/` | lista de cores | `_next_round()` → `_play_sequence()` → confere cada clique | estrelas pelos erros |
| `lights/` | lista de 0 e 1 | `_press()` inverte a peça e as 4 vizinhas | `solve()` por eliminação de Gauss |
| `sokoban/` | texto `# . $ * @ +` | `try_move()` empurra a caixa se atrás estiver livre | `solve_first_push()`, busca em largura |
| `sliding/` | lista com 0 = buraco | `_move_line()` empurra a fila | A* no 3x3 |
| `pipes/` | número com as saídas (1, 2, 4, 8) | `_turn()` gira → `connected()` segue a água | `generate()` faz fases sempre com solução |
| `match3/` | grade de cores | `_try_swap()` → `_resolve()`: acha grupos → some → `_fall()` | `find_move()`; sem jogada → embaralha |
| `jigsaw/` | peças com `target` | `_grab()` → `_drop()` → perto de `snap` → `_place()` | — |

## Como copiar para outro projeto
1. Copie `common/` e a pasta do puzzle.
2. Para usar sem o menu: instancie a cena do puzzle e chame `start(fase, Rect2(...))`.
   Ligue os sinais `solved` e `sound_requested`.
3. Para usar com o menu: copie também `menu/` e `autoloads/`.

## O que cada pasta precisa
- **Input Map** (rode `tools/setup_input.gd` ou copie do `project.godot`):
  `move_left`, `move_right`, `move_up`, `move_down`, `accept`, `rotate_back`,
  `undo`, `redo`, `restart`, `hint`, `back`, `debug_skip`.
- **Autoloads** (só `menu/` e `common/shell/` usam):
  - `Sfx`: sons;
  - `Progress`: save em `user://progress.cfg`;
  - `Router`: troca de tela.
- Os puzzles (`memory/` … `jigsaw/`) não usam autoload.
- Não usa camadas de colisão.

## Ferramentas (`tools/`)
- `smoke_test.gd`: joga todas as fases sozinho e confere 103 itens.
  ```
  godot --headless --path . -s res://tools/smoke_test.gd
  ```
- `make_resources.gd`: recria as cartas, as fases em Resource e os `info.tres`.
- `setup_input.gd`: recria o Input Map.

## Janela e tela cheia

- Abre maximizada (Display > Window > Size > Mode = Maximized).
- **F11** liga e desliga a tela cheia: autoload `ScreenMode` (`screen_mode/`), ação `toggle_fullscreen`. Se a ação faltar, ele mesmo cria.
- O jogo é desenhado na resolução da janela (`canvas_items`), então fica nítido acima de HD (1080p, 1440p, 4K). O tamanho do `viewport` é só a base das posições e do HUD.
- A janela maximizada raramente é 16:9: aparecem faixas pretas dos lados ou em cima (`aspect = keep`). Em tela cheia num monitor 16:9, não.

## Limitações

- Sem exportação para a web.
- Classe com nome igual a outro projeto: `CardData` (`cartas/`).
- Lista de toda a biblioteca: [../OBSERVACOES.md](../OBSERVACOES.md).
