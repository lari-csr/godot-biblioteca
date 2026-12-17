# cartas

Sistema de cartas reutilizável, em Godot 4.7 com GDScript tipado. Rode (F5) e escolha a demo no menu.

**Para entender o código:** cada pasta tem um `COMO_FUNCIONA.md` curto. Comece por `card/`, `hand/` e `effects/`.

## O que tem

- **Carta:** dados em Resource, cena com moldura, arte, nome, custo e texto que encolhe para caber. Frente e verso com animação de virar. Sobe e aumenta com o mouse, escurece quando não dá para jogar, inclina ao ser arrastada.
- **Mão e mesa:** leque com limite de cartas, arrastar e soltar em áreas que se destacam, volta se soltar errado, seta de mira para cartas com alvo. Mouse e controle.
- **Pilhas:** baralho, descarte e removidas. Embaralhar com semente opcional, descarte volta quando o baralho acaba, contador em cada pilha, tela para ver o descarte, cartas voando.
- **Regras:** turnos com fases (comprar, jogar, fim), energia por turno, efeitos em Resource que se combinam (dano, cura, escudo, comprar, energia), fila de efeitos, oponente que joga sozinho.
- **Sensação:** brilho nas cartas jogáveis, tremor e números subindo, sons gerados por código.
- **Demos:** batalha, comparar atributos e montar baralho (salvo, e usado na batalha).
- **15 cartas de batalha**, 5 ações do inimigo e 16 criaturas com atributos.

## Controles

| Ação | Mouse e teclado | Controle |
|---|---|---|
| Escolher carta | passar o mouse / ←→ | direcional |
| Jogar carta | arrastar e soltar (ataques: arrastar para cima e mirar) / Enter | A |
| Cancelar | clique direito / Esc | B |
| Fim do turno | botão ou E | Y |
| Ver descarte | clique na pilha ou Tab | X |
| **Debug: comprar qualquer carta** | F1 | Back |
| Menu | Esc | B |

## Pastas

| Pasta | O que é | Precisa de |
|---|---|---|
| `card/` | `CardData`, `CardView` (cena), `CardArt`, `FitLabel`, `CardLibrary` | `effects/` |
| `effects/` | `EffectData` e os 5 efeitos, `EffectContext`, `EffectQueue` | `card/` |
| `drop_zone/` | `DropZone`: área ou alvo para soltar | `card/` |
| `hand/` | `Hand` (leque, arrastar, mira, controle), `TargetArrow` | `card/`, `drop_zone/`; ações `nav_left`, `nav_right`, `confirm`, `cancel` |
| `piles/` | `CardPile`, `DeckPiles`, `PileView`, `PileBrowser` | `card/`; ações `nav_*`, `confirm`, `cancel`, `view_discard` |
| `turns/` | `TurnManager`, `Energy` | nada |
| `fighter/` | `Fighter`: vida, escudo, intenção | `card/` |
| `fx/` | `FloatingText`, `Shake` | nada |
| `opponent/` | `SimpleOpponent` | `card/`, `effects/` |
| `deck/` | `DeckData`, `SavedDeck` | `card/` |
| `sfx/` | sons (autoload `Sfx`) | nada |
| `demos/` | as três demos | tudo acima |
| `data/` | as cartas (`.tres`) | `card/`, `effects/`, `deck/` |

- **Input Map:** `nav_left`, `nav_right`, `nav_up`, `nav_down`, `confirm`, `cancel`, `end_turn`, `view_discard`, `debug_draw`.
- **Autoload:** só `Sfx` (som). Os componentes não usam; as demos sim.
- **Sem camadas de colisão** (cliques usam retângulos).

## Como funciona

Resumo por mecânica. Detalhes no `COMO_FUNCIONA.md` de cada pasta.

### Carta (`card/`)
- **Nós:** `CardView` (`Node2D`, `card_view.tscn`). Dados em `CardData` (Resource). A arte vem do `CardArt`; o texto, do `FitLabel`.
- **Sinal:** `flipped`.
- **A cada frame:** desliza até `target_position`, `target_rotation` e `target_scale`. Quem escolhe esses valores é a mão.
- **`flip()`:** encolhe → troca o lado → volta → `flipped`.

### Mão (`hand/`)
- **Nós:** `Hand` (`Node2D`) com as `CardView` filhas e uma `TargetArrow`.
- **Sinais:** `play_requested(carta, área)`, `play_refused(carta)`, `hovered_changed`, `changed`.
- **Ordem:**
  1. `add_card()` cria a carta, que vem voando → `layout()` refaz o leque.
  2. Passou o mouse → a carta sobe → `hovered_changed`.
  3. Arrastou:
     - sem alvo → segue o mouse;
     - com alvo → para no meio e mostra a seta.
  4. Soltou numa `DropZone` que aceita → `play_requested`. Soltou fora → volta.
  5. `can_play()` diz não → `play_refused`.

### Área de soltar (`drop_zone/`)
- **Nó:** `DropZone` (`Node2D`, com retângulo próprio, sem física).
- **Sinal:** `card_dropped`.
- **Tipos:** `AREA` (mesa) e `TARGET` (filha do inimigo).
- **Visual:** fica `active` quando aceita a carta segurada e `highlighted` com a carta em cima.

### Efeitos (`effects/`)
- **Nós:** nenhum. `EffectData` (Resource) e `EffectQueue` (`Node`).
- **Sinais:** `effect_started`, `emptied`.
- **Ordem:**
  1. `push_card(carta, contexto)` põe os efeitos na fila.
  2. Cada `apply()` age e devolve o tempo de espera.
  3. Espera → próximo efeito.
  4. Fila vazia → `emptied`.

### Pilhas (`piles/`)
- **Objetos:**
  - `CardPile` e `DeckPiles` são só dados (`RefCounted`).
  - `PileView` desenha a pilha com contador.
  - `PileBrowser` é a tela de grade.
- **Sinais:** `CardPile.changed`, `DeckPiles.reshuffled`, `PileView.clicked`, `PileBrowser.card_picked` / `closed`.
- **`draw_card()`:** baralho vazio → o descarte volta embaralhado (com a semente) → `reshuffled`.

### Turnos e energia (`turns/`)
- **Nós:** `TurnManager` e `Energy`.
- **Sinais:** `turn_started`, `phase_changed(lado, fase)`, `Energy.changed`.
- **Ordem:**
  1. COMPRAR → JOGAR → FIM → troca de lado.
  2. Em cada fase, quem ouve `phase_changed` faz o trabalho e chama `next_phase()`.

### Lutador (`fighter/`)
- **Nó:** `Fighter` (`Node2D`): vida, escudo e intenção.
- **Sinais:** `damaged(dano, bloqueado)`, `healed`, `block_changed`, `died`.
- **Dano:** `take_damage()` gasta o escudo primeiro, depois a vida.

### Batalha: ordem ao jogar uma carta (`demos/battle/`)
1. `hand.play_requested` → confere o turno e `energy.spend(custo)`. Falhou → `play_refused`.
2. A carta sai da mão e vai para o meio da tela.
3. `queue.push_card()` → espera `emptied`.
4. A carta voa para o descarte (ou é removida, se `exhaust`).
5. `Fighter.died` → vitória ou derrota.

### Outros
- **`SimpleOpponent`:** só funções: sorteia a ação, escolhe a carta mais cara que cabe na energia, escolhe o melhor atributo.
- **`SavedDeck`:** salva os caminhos dos `.tres` em `user://deck.cfg`.
- **`Sfx`** (autoload): sons gerados por código, 10 players em rodízio.

## Como copiar

1. Copie as pastas de que precisa (veja a tabela).
2. Crie as ações do Input Map (ou rode `tools/setup_input.gd`).
3. Carta nova: duplique um `.tres` de `data/cards/` e mude no Inspector.
4. Efeito novo: estenda `EffectData` (veja `effects/COMO_FUNCIONA.md`).

## Ferramentas (`tools/`)

- `setup_input.gd`: cria as ações do Input Map.
- `build_data.gd`: gera as cartas em `data/` (sobrescreve).
- `smoke_test.gd`: testa tudo. Rodar: `godot --headless --path . -s res://tools/smoke_test.gd`

## Janela e tela cheia

- Abre maximizada (Display > Window > Size > Mode = Maximized).
- **F11** liga e desliga a tela cheia: autoload `ScreenMode` (`screen_mode/`), ação `toggle_fullscreen`. Se a ação faltar, ele mesmo cria.
- O jogo é desenhado na resolução da janela (`canvas_items`), então fica nítido acima de HD (1080p, 1440p, 4K). O tamanho do `viewport` é só a base das posições e do HUD.
- A janela maximizada raramente é 16:9: aparecem faixas pretas dos lados ou em cima (`aspect = keep`). Em tela cheia num monitor 16:9, não.

## Limitações

- Sem menu de pausa e sem exportação para a web.
- Classes com nome igual a outros projetos: `CardData`, `FloatingText`.
- Lista de toda a biblioteca: [../OBSERVACOES.md](../OBSERVACOES.md).
