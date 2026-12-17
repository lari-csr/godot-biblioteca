# point-and-click

Sistema reutilizável de aventura de apontar e clicar, em Godot 4.7 com GDScript tipado. Rode (F5) e escolha a demo no menu.

**Para entender o código:** cada pasta tem um `COMO_FUNCIONA.md` curto. Comece por `adventure/` e `hotspot/`.

## O que tem

- **Cenários:** salas ligadas por portas e setas, com transição. Close em detalhes (gaveta, relógio) com "Voltar".
- **Cursor:** muda conforme o objeto (olhar, pegar, usar, falar, sair). Nome ao passar o mouse e contorno no objeto.
- **Áreas clicáveis** de formato livre, desenhadas com polígono.
- **Personagem** que anda até o clique, desvia de obstáculos e diminui no fundo. Liga e desliga com `use_character`.
- **Objetos em Resource:** nome, descrição e ações (olhar, interagir, usar item), com condições.
- **Inventário:** itens em Resource, usar item no cenário, combinar dois itens, resposta quando não serve, item voando até a barra.
- **Estado do mundo:** variáveis salvas em arquivo, salas que lembram o que mudou, diário de pistas, cadeado com senha.
- **Objetos escondidos:** lista riscada, silhuetas, lugares sorteados, dica com espera, penalidade por erros seguidos.
- **Demos:** sala de fuga (3 cenários) e objetos escondidos (10 objetos). Solução em `demos/COMO_FUNCIONA.md`.

## Controles

| Ação | Tecla |
|---|---|
| Interagir (pegar, usar, falar, sair) | clique esquerdo |
| Olhar | clique direito |
| Selecionar item / combinar | clique no item, depois no outro item |
| Usar item no cenário | clique no item, depois no objeto |
| Soltar item | clique direito ou Esc |
| Diário | J |
| Dica (objetos escondidos) | H |
| **Debug: mostrar áreas clicáveis** | F1 |
| Voltar / menu | Esc |

## Pastas

| Pasta | O que é | Precisa de |
|---|---|---|
| `walk/` | `WalkArea`, `WalkObstacle`, `AdventureCharacter` | nada |
| `inventory/` | `ItemData`, `RecipeData`, `ItemIcon`, `InventoryBar` | nada |
| `hotspot/` | `Hotspot`, `ObjectData`, `ActionData`, `ItemUseData` | `inventory/` |
| `room/` | `Room`, `FlagToggle` | `hotspot/`, `walk/` |
| `world_state/` | `WorldState`: variáveis, itens, diário, save | `inventory/` |
| `cursor/` | `AdventureCursor` | `hotspot/`, `inventory/` |
| `ui/` | `SayBox`, `JournalPanel` | nada |
| `keypad/` | `Keypad`: cadeado com senha (um close) | `room/`, `hotspot/` |
| `adventure/` | `Adventure`: o controlador | todas acima; ações `back`, `journal`, `debug_areas` |
| `hidden_object/` | `HiddenTarget`, `HiddenList`, `HiddenObjectGame` | `inventory/`, `cursor/`; ações `hint`, `debug_areas`, `back` |
| `demos/` | as duas demos | tudo |
| `menu/` | menu principal | `adventure/` |

- **Input Map:** `back` (Esc), `journal` (J), `hint` (H), `debug_areas` (F1). Cliques do mouse são lidos direto.
- **Sem autoload** e **sem camadas de colisão** (os cliques usam polígonos).

## Como funciona

Resumo por mecânica. Detalhes no `COMO_FUNCIONA.md` de cada pasta.

### O controlador (`adventure/`)
- **Nó:** `Adventure` (`Node`, raiz da cena do jogo). Cria sozinho a interface: `InventoryBar`, `SayBox`, `JournalPanel` e `AdventureCursor`.
- **Sinais:** `room_changed`, `ended`.
- **Ordem de um clique:**
  1. O mouse mexe → `room.hotspot_at(ponto)` → muda o cursor e o contorno.
  2. Clique → o `AdventureCharacter` anda até o `walk_point` → `arrived`.
  3. Escolhe a ação pelo botão:
     - esquerdo → `on_interact`;
     - direito → `on_look`;
     - item selecionado → `item_uses`.
  4. `run(ação)` executa, em ordem:
     1. texto;
     2. variáveis;
     3. tira item, dá item (voando);
     4. pista no diário;
     5. close;
     6. salva;
     7. fim ou troca de sala.
  5. Variável mudou → `room.refresh(flags)` mostra e esconde objetos.

### Áreas clicáveis (`hotspot/`)
- **Nó:** `Hotspot` (`Polygon2D`, invisível no jogo; o desenho fica nos filhos). Dados: `ObjectData` → `ActionData` / `ItemUseData`.
- **Sem sinais:** o `Adventure` pergunta e roda.
- **Escolha da ação:** em cada lista vale a primeira que passa em `if_flags` e `unless_flags`. Item que não serve → `wrong_item_text`.

### Salas e close (`room/`, `keypad/`)
- **Nó:** `Room` (`Node2D`): desenho + `WalkArea` + `Hotspot`s + `Entries` (`Marker2D`).
- **Sinal:** `action_requested(ação)`, que os closes com script próprio usam.
- **Keypad:** é uma `Room` de close. Rodinhas → "Abrir" → senha certa → `action_requested(open_action)`.
- **FlagToggle:** mostra os filhos só com a variável ligada (ou desligada).

### Andar (`walk/`)
- **Nós:** `WalkArea` (`Polygon2D` do chão), `WalkObstacle` (buracos) e `AdventureCharacter`.
- **Sinal:** `arrived`.
- **Ordem:**
  1. `rebuild()` encolhe o chão e aumenta os obstáculos (`margin`).
  2. Os cantos viram um grafo; liga os pares que se veem.
  3. `find_path()` com A*.
  4. O boneco anda e diminui conforme o y (`far_scale` / `near_scale`).

### Inventário e estado (`inventory/`, `world_state/`)
- **InventoryBar** (`Control`): sinal `item_clicked(item, direito)`.
  - Esquerdo seleciona ou combina (`RecipeData`).
  - Direito olha.
- **WorldState** (`RefCounted`, não é autoload): variáveis, itens, pistas e sala atual.
  - Sinais: `flags_changed`, `inventory_changed`, `journal_changed`.
  - `save()` grava em `user://adventure.cfg`.

### Cursor e interface (`cursor/`, `ui/`)
- **AdventureCursor:** esconde o do sistema e desenha o `mode` conforme o `verb` do objeto, com o nome e o item ao lado.
- **SayBox:** `say(texto)` some sozinho.
- **JournalPanel:** `open(pistas)` → sinal `closed`.

### Objetos escondidos (`hidden_object/`)
- **Nós:** `HiddenObjectGame` (raiz), `HiddenTarget` (com `Marker2D` filhos = lugares possíveis) e `HiddenList`.
- **Sinais:** `target_found`, `penalty_started`, `completed`.
- **Ordem:**
  1. Cada alvo sorteia um `Marker2D` e um giro.
  2. Clique certo → voa até a lista e risca → `target_found`.
  3. `wrong_limit` erros seguidos → `penalty_started`.
  4. Achou tudo → `completed`.

## Como copiar

1. Copie as pastas de que precisa (veja a tabela).
2. Crie as ações do Input Map (ou rode `tools/setup_input.gd`).
3. Monte as salas no editor: `Room` → desenho → `WalkArea` → `Hotspot`s → `Entries`.
4. Crie uma cena com um nó `Adventure` e aponte `start_room`.

## Ferramentas (`tools/`)

- `setup_input.gd`: cria as ações do Input Map.
- `build_demos.gd`: gera as cenas e itens das demos (sobrescreve).
- `smoke_test.gd`: teste de tudo, incluindo a sala de fuga inteira. Rodar: `godot --headless --path . -s res://tools/smoke_test.gd`

## Janela e tela cheia

- Abre maximizada (Display > Window > Size > Mode = Maximized).
- **F11** liga e desliga a tela cheia: autoload `ScreenMode` (`screen_mode/`), ação `toggle_fullscreen`. Se a ação faltar, ele mesmo cria.
- O jogo é desenhado na resolução da janela (`canvas_items`), então fica nítido acima de HD (1080p, 1440p, 4K). O tamanho do `viewport` é só a base das posições e do HUD.
- A janela maximizada raramente é 16:9: aparecem faixas pretas dos lados ou em cima (`aspect = keep`). Em tela cheia num monitor 16:9, não.

## Limitações

- Sem menu de pausa e sem exportação para a web.
- Classes com nome igual a outros projetos: `ItemData`, `ItemIcon`, `InventoryBar`, `RecipeData`, `Room`.
- Lista de toda a biblioteca: [../OBSERVACOES.md](../OBSERVACOES.md).
