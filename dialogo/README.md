# dialogo

Sistema de diálogo reutilizável, em Godot 4.7 com GDScript tipado. Rode (F5) e escolha a demo no menu.

**Para entender o código:** cada pasta tem um `COMO_FUNCIONA.md` curto. Comece por `dialogue/` (tem o formato do JSON).

## O que tem

- **Caixa de texto:** digitação com velocidade ajustável (clique completa, o próximo avança), nome e retrato com expressões (normal, feliz, triste, bravo), voz com bipes diferentes por personagem, BBCode (cores, tremer, ondular), pausas no meio da fala, automático, pular, histórico. Balão sobre a cabeça como alternativa.
- **Conteúdo:** falas em JSON, escolhas, variáveis e condições, escolha com tempo limite, eventos por sinal (dar item, tocar som, trocar cena), afinidade por personagem, português e inglês (falas e interface).
- **Quiz:** perguntas em JSON, alternativas embaralhadas, tempo por pergunta, certo/errado com explicação, pontos e revisão das erradas.
- **Demos:** visual novel com dois finais, NPC num mapa visto de cima, quiz com 10 perguntas.
- **Debug:** F1 mostra as variáveis do diálogo.

## Controles

| Ação | Teclado e mouse | Controle |
|---|---|---|
| Avançar / completar texto | clique, Enter ou Espaço | A |
| Escolher opção | clique, ↑/↓ + Enter, ou 1-9 | direcional + A |
| Automático | Q | RB |
| Pular | Tab | Y |
| Histórico | H | X |
| Andar (mapa) | WASD / setas | analógico / direcional |
| Conversar (mapa) | E | A |
| **Debug: variáveis** | F1 | Back |
| Voltar / menu | Esc | B |

Idioma e velocidade do texto: no menu.

## Pastas

| Pasta | O que é | Precisa de |
|---|---|---|
| `settings/` | `Settings`: idioma, velocidade, automático | nada |
| `i18n/` | traduções da interface (`ui.csv`) | nada |
| `characters/` | `CharacterData`, `Portrait` | nada |
| `text/` | `TextParser`, `TypewriterLabel` | nada |
| `voice/` | `Voice`: bipes | `characters/` |
| `dialogue/` | `DialogueRunner`, `DialogueState`, `DialogueLine` | `characters/`, `text/`, `settings/` |
| `views/` | `DialogueView`, `DialogueBox`, `SpeechBubble` | `dialogue/`, `voice/`; ações `confirm`, `interact`, `nav_up`, `nav_down`, `auto_advance`, `skip`, `history` |
| `history/` | `HistoryPanel` | ações `history`, `cancel` |
| `debug/` | `DebugVars` | `dialogue/`; ação `debug_vars` |
| `npc/` | `Talkable`, `MapCharacter` | `characters/`; camada 2 (jogador); ação `interact` |
| `quiz/` | `Quiz`, `QuizView` | `settings/`; ação `cancel` |
| `sfx/` | sons (autoload `Sfx`) | nada |
| `demos/` | as três demos | tudo acima |
| `data/` | personagens (`.tres`), falas e quiz (`.json`) | — |

- **Input Map:** `confirm`, `cancel`, `nav_up`, `nav_down`, `move_left`, `move_right`, `move_up`, `move_down`, `interact`, `auto_advance`, `skip`, `history`, `debug_vars`.
- **Camadas de colisão (só o mapa):** 1 mundo, 2 jogador.
- **Autoload:** só `Sfx` (som). Os componentes não usam; as demos sim.

## Como funciona

Resumo por mecânica. Detalhes no `COMO_FUNCIONA.md` de cada pasta (o formato do JSON está em `dialogue/`).

### Núcleo do diálogo (`dialogue/`)
- **Nós:** `DialogueRunner` (`Node`, não desenha nada). O estado fica num `DialogueState` (`RefCounted`): variáveis, afinidade, visitas e histórico.
- **Sinais:** `started`, `line_started(fala)`, `choices_started(opções, tempo)`, `event_triggered(nome, args)`, `ended`. `DialogueState.changed`.
- **Ordem:**
  1. `start(json, nó)` → `started`.
  2. Para cada passo do nó:
     - `if` falso → pula;
     - `set` / `affinity` → muda o estado;
     - `event` → `event_triggered`;
     - fala → `line_started` e espera `advance()`.
  3. Escolha → `choices_started` → espera `choose(i)` ou `choose_timeout()`.
  4. `goto` → outro nó; `end` → `ended`.

### Texto e voz (`text/`, `voice/`)
- **TypewriterLabel** (`RichTextLabel`):
  1. O `TextParser` tira os `[wait=x]` e troca as `{variáveis}`.
  2. A cada frame, aumenta `visible_characters`.
  3. Cada letra → `character_typed`. Acabou → `typing_finished`.
- **Voice:** ligada em `character_typed`; toca um bipe gerado com o tom do personagem.

### Caixa e balão (`views/`)
- **Nós:** `DialogueView` (base, `Control`) → `DialogueBox` (caixa embaixo) ou `SpeechBubble` (sobre a cabeça).
- **Sinais:** `line_finished`, `history_requested`.
- **Ordem:**
  1. Ouve `line_started` → põe nome, retrato e voz → digita.
  2. `confirm` durante a digitação → completa; depois → `runner.advance()`.
  3. `choices_started` → cria botões (com barra de tempo, se houver) → `runner.choose(i)`.

### Personagens (`characters/`)
- `CharacterData` (Resource): id, nome, cor, voz, cores.
- `Portrait` desenha o rosto com formas conforme `mood`.

### Histórico, debug e idioma (`history/`, `debug/`, `settings/`)
- **HistoryPanel** (`CanvasLayer`): `open(state.history)` → sinal `closed`.
- **DebugVars:** ouve `state.changed` e lista variáveis, afinidade e visitas.
- **Settings:** funções estáticas, não é autoload.
  - `pick({"pt":…, "en":…})` escolhe o texto da fala;
  - a interface traduz por `i18n/ui.csv` (`TranslationServer`).

### NPC no mapa (`npc/`)
- **Nó:** `Talkable` (`Area2D`, máscara 2).
- **Sinais:** `player_near_changed`, `talk_requested(talkable)`.
- **Ordem:**
  1. O jogador entra → mostra "[E] Conversar".
  2. `interact` → `talk_requested`.
  3. A demo chama `runner.start(json, start_node)`.

### Quiz (`quiz/`)
- **Objetos:** `Quiz` (lógica, sem nó visual) e `QuizView` (`Control`).
- **Sinais:** `answered`, `finished`, `menu_requested`.
- **Ordem:**
  1. `start(json)` embaralha as alternativas.
  2. `answer(i)` confere (`-1` = acabou o tempo) → pinta certa e errada e mostra a explicação.
  3. No fim: pontos e revisão das erradas.

## Como copiar

1. Copie as pastas de que precisa (veja a tabela) e crie as ações (ou rode `tools/setup_input.gd`).
2. Na cena: um `DialogueRunner` (com os personagens) e uma `DialogueBox` com `runner` apontando para ele.
3. `runner.start("res://minhas_falas.json")`.
4. Ouça `runner.event_triggered` para os eventos do seu jogo.

## Ferramentas (`tools/`)

- `setup_input.gd`: cria as ações do Input Map.
- `build_characters.gd`: gera os personagens em `data/characters/` (sobrescreve).
- `smoke_test.gd`: testa tudo. Rodar: `godot --headless --path . -s res://tools/smoke_test.gd`

## Janela e tela cheia

- Abre maximizada (Display > Window > Size > Mode = Maximized).
- **F11** liga e desliga a tela cheia: autoload `ScreenMode` (`screen_mode/`), ação `toggle_fullscreen`. Se a ação faltar, ele mesmo cria.
- O jogo é desenhado na resolução da janela (`canvas_items`), então fica nítido acima de HD (1080p, 1440p, 4K). O tamanho do `viewport` é só a base das posições e do HUD.
- A janela maximizada raramente é 16:9: aparecem faixas pretas dos lados ou em cima (`aspect = keep`). Em tela cheia num monitor 16:9, não.

## Limitações

- Sem menu de pausa e sem exportação para a web.
- `class_name Settings` tem o mesmo nome do autoload `Settings` do `base/`: para usar os dois juntos, renomeie um.
- Lista de toda a biblioteca: [../OBSERVACOES.md](../OBSERVACOES.md).
