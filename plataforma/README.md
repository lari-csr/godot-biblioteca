# plataforma

Jogo de plataforma 2D visto de lado (Godot 4.7, GDScript tipado, renderizador Compatibility).
A cena principal `level/test_level.tscn` é uma fase de teste dividida em 13 áreas, uma por mecânica,
com o nome e a explicação escritos na tela.

**Para entender o código:** cada pasta tem um `COMO_FUNCIONA.md` curto. Comece pelo `player/COMO_FUNCIONA.md`.

## O que tem

**Jogador** (`player/`), com máquina de estados: parado, correndo, pulando, caindo, na parede, dash e escada.
Cada habilidade liga e desliga no Inspetor (grupos do script):

- Aceleração e desaceleração (`use_acceleration`)
- Pulo com altura variável (`variable_jump`), definido por altura e tempo até o topo
- Coyote time (`coyote_enabled`) e jump buffer (`buffer_enabled`)
- Gravidade maior na queda (`heavy_fall`) e velocidade máxima de queda (`max_fall_speed`)
- Pulo duplo (`double_jump_enabled`, `air_jumps`)
- Deslizar e pular na parede (`wall_enabled`)
- Dash em 8 direções (`dash_enabled`, `dash_eight_directions`); o corpo escurece quando o dash está gasto
- Escada (`ladder_enabled`) e descer da plataforma vazada (`drop_through_enabled`)
- Sensação: estica no pulo e achata ao cair (`squash_stretch`), poeira ao pousar (`landing_dust`), rastro do dash (`dash_trail`)
- `show_state` mostra o nome do estado acima do jogador

**Fase:** TileMapLayer (chão, pedra e plataforma vazada), plataformas móveis, plataformas que caem e
voltam, escada, mola, espinhos com volta ao último checkpoint, moedas com contador, inimigo que anda e vira
na beirada (pular em cima derrota), inimigo que atira (pisca antes) e chefe com 3 fases e barra de vida.
Sons gerados por código (autoload `Sfx`). Câmera com limites da fase que olha à frente do jogador.

## Controles

| Ação | Teclado | Controle |
|---|---|---|
| Andar | A/D ou ←/→ | Analógico ou D-pad |
| Pular (segure para ir mais alto) | Espaço, K ou Z | A |
| Dash (com direção = dash nessa direção) | Shift, J ou X | X ou RB |
| Subir/descer escada, descer da plataforma vazada | W/S ou ↑/↓ | Analógico ou D-pad |
| Ligar/desligar habilidades (só na fase de teste) | 1 a 0 | — |
| Voltar ao checkpoint (só na fase de teste) | R | — |

## Pastas e o que cada uma precisa

| Pasta | O que é | Precisa de |
|---|---|---|
| `player/` | `Player` (CharacterBody2D). Sinais `state_changed`, `jumped`, `landed`, `died`. Métodos `bounce(força)`, `die()`, `respawn(pos)`. Origem nos pés. | Ações `move_left`, `move_right`, `move_up`, `move_down`, `jump`, `dash`. Camada 2; máscara 1 + 3 |
| `camera/` | `LookAheadCamera` (script para um Camera2D): `target`, `limits_from` (TileMapLayer), `snap()`. | Nada |
| `tiles/` | `tiles.png` e `tileset.tres`: tile sólido na camada 1, tábua vazada (one-way) na camada 3. | Nada |
| `moving_platform/` | AnimatableBody2D que vai e volta (`travel`, `duration`, `pause`, `one_way`). O caminho aparece no editor. | Nada |
| `falling_platform/` | Treme, cai e volta (`shake_time`, `respawn_time`). Sinais `fell`, `respawned`. | Jogador na camada 2 |
| `ladder/` | Area2D no grupo `ladder`; origem no topo, `height` para baixo. Ponha uma tábua vazada no topo. | Camada 5 (o `ladder_layer` do jogador) |
| `spring/` | Chama `bounce(strength)` em quem pisa. Sinal `bounced`. | Jogador na camada 2 |
| `spikes/` | Chama `die()` em quem encosta (`width` em pixels). Sinal `touched`. | Jogador na camada 2 |
| `checkpoint/` | `Checkpoint`: sinal `activated`, `respawn_position`. Grupo `checkpoint`. | Jogador na camada 2 |
| `coin/` | Sinal `collected(moeda, valor)`. Grupo `coin`. | Jogador na camada 2 |
| `enemy_walker/` | Anda, vira na parede/beirada. Pisão chama `bounce()` no jogador; de lado chama `die()`. Sinal `defeated`. | Camada 4; máscara 1 + 3; jogador na camada 2 |
| `projectile/` | Tiro reto (`Area2D`): chama `die()` em quem acerta; some no mundo. Sinal `hit`. | Máscara 1 + 2 |
| `enemy_shooter/` | Parado, vira e atira quando vê o jogador (raio de visão); pisca antes. Pisão derrota. Sinais `fired`, `defeated`. | `projectile/`; `target`; camada 4 |
| `boss/` | Chefe de 3 fases (anda, pula, leque de tiros, ondas no chão), aviso antes de atacar, `reset()`. Sinais `woke`, `health_changed`, `phase_changed`, `hurt`, `warned`, `fired`, `slammed`, `defeated`. | `projectile/`; `target`; camada 4 |
| `sfx/` | Autoload `Sfx`: sons gerados por código (`Sfx.play(id)`). | Autoload `Sfx` |
| `level/` | Fase de teste (`level.gd`: moedas, checkpoints, renascer, atalhos, sons, barra do chefe) e HUD. | Tudo acima |

**Camadas de colisão (2D):** 1 = mundo, 2 = jogador, 3 = plataforma vazada, 4 = inimigo, 5 = escada.
Para descer da plataforma vazada, o jogador desliga a camada 3 da própria máscara por um instante,
por isso plataformas vazadas (tiles ou `moving_platform` com `one_way`) precisam estar na camada 3.

Só o som usa autoload (`Sfx`), e só a fase chama. Objetos falam com o jogador por nome de método
(`bounce`, `die`), então funcionam com qualquer personagem que tenha esses métodos.

**Como copiar uma mecânica:** copie a pasta para o seu projeto no mesmo caminho (ou ajuste o caminho do
script na cena), crie as ações do Input Map e confira as camadas acima. Para recriar as ações:
`godot --headless --path . -s res://tools/setup_input.gd`.

## Como funciona

Resumo por mecânica. Detalhes no `COMO_FUNCIONA.md` de cada pasta.

### Jogador (`player/`)
- **Nós:** `Player` (`CharacterBody2D`, origem nos pés), corpo desenhado, partículas de poeira e rastro, `StateLabel`.
- **Sinais:** `state_changed(nome)`, `jumped`, `landed`, `died`.
- **Ordem a cada frame:**
  1. `_read_input()` lê as teclas e desconta os timers de coyote, buffer e dash.
  2. A função do estado decide a velocidade: `_state_ground`, `_state_air`, `_state_wall`, `_state_dash` ou `_state_climb`.
  3. `move_and_slide()`.
  4. `_check_transitions()` troca de estado (ex.: saiu do chão → caindo; tocou o chão → `landed`).
- **Pulo:** a gravidade e a velocidade do pulo saem de `jump_height` e `time_to_peak`. Soltar o botão cedo corta a subida.
- **Plataforma vazada:** apertar para baixo no chão desliga a camada 3 da máscara por `drop_time`.
- **Métodos que os objetos chamam:** `bounce(força)`, `die()` e `respawn(posição)`.

### Câmera (`camera/`)
- `LookAheadCamera` (`Camera2D`), sem sinais.
- Guarda a direção da corrida → o olhar anda até `look_ahead_distance`.
- `limits_from` usa a área pintada do `TileMapLayer` como limite.

### Objetos da fase
| Pasta | Nó | O que acontece | Sinal |
|---|---|---|---|
| `moving_platform/` | `AnimatableBody2D` | Tween em loop vai e volta; quem está em cima anda junto | — |
| `falling_platform/` | `AnimatableBody2D` + área `Detector` | IDLE → pisou → SHAKING → FALLING → GONE → volta | `fell`, `respawned` |
| `ladder/` | `Area2D` no grupo `ladder` | só marca o lugar: o jogador procura a escada e entra no estado "escada" | — |
| `spring/` | `Area2D` | quem entra e tem `bounce` (sem estar subindo) → `bounce(strength)` | `bounced` |
| `spikes/` | `Area2D` (`@tool`) | quem encosta e tem `die` → `die()` | `touched` |
| `checkpoint/` | `Area2D` no grupo `checkpoint` | encostou → `activate()` → bandeira verde | `activated(checkpoint)` |
| `coin/` | `Area2D` no grupo `coin` | encostou → sobe e some | `collected(moeda, valor)` |
| `enemy_walker/` | `CharacterBody2D` + `LedgeCheck` (RayCast) + `Hitbox` | vira na parede ou sem chão à frente. Jogador caindo por cima → pisão (`bounce`); de lado → `die()` | `defeated` |
| `enemy_shooter/` | `CharacterBody2D` + `Hitbox` + `Muzzle` | raio até o jogador livre → conta; pisca `windup` antes → atira `projectile` | `fired`, `defeated` |
| `boss/` | `CharacterBody2D` + `Hitbox`, enum de estados | dorme → anda → treme (aviso) → pula ou atira em leque; pisão tira 1 de vida e muda de fase em 4 e 2 | `woke`, `phase_changed`, `defeated`... |

### A fase liga tudo (`level/level.gd`)
1. Acha moedas e checkpoints pelos grupos e liga `collected` e `activated`.
2. `collected` → soma moedas → HUD.
3. `activated` → novo ponto de renascer; desativa o anterior.
4. `player.died` → espera `respawn_delay` → `player.respawn(ponto do checkpoint)`.
5. Caiu abaixo da fase → `die()`.
6. Sons: liga os sinais do jogador e, pelo nome do sinal (`bounced`, `defeated`, `fell`, `fired`), os dos objetos ao `Sfx`.
7. Chefe: `woke` mostra a barra no HUD; `health_changed` atualiza; jogador morreu → `reset()` no chefe.

## Ferramentas (`tools/`, fora do jogo exportado)

- `build_enemies.gd`: gera `projectile.tscn`, `enemy_shooter.tscn` e `boss.tscn`.
- `smoke_test.gd`: roda a fase sozinho e confere cada mecânica com entradas simuladas.
  `godot --headless --path . -s res://tools/smoke_test.gd`
- `build_level.gd`: gera `level/test_level.tscn` (pinta os tiles e posiciona os objetos, área por área).
  Sobrescreve a cena: se você editar a fase no editor, não rode de novo.
- `gen_tiles.gd` e `build_tileset.gd`: geram `tiles/tiles.png` e `tiles/tileset.tres`
  (rode `godot --headless --path . --import` entre os dois).

## Janela e tela cheia

- Abre maximizada (Display > Window > Size > Mode = Maximized).
- **F11** liga e desliga a tela cheia: autoload `ScreenMode` (`screen_mode/`), ação `toggle_fullscreen`. Se a ação faltar, ele mesmo cria.
- O jogo é desenhado na resolução da janela (`canvas_items`), então fica nítido acima de HD (1080p, 1440p, 4K). O tamanho do `viewport` é só a base das posições e do HUD.
- A janela maximizada raramente é 16:9: sobra espaço dos lados, que mostra mais do cenário (`aspect = expand`).

## Limitações

- Som só com bipes gerados por código; sem música.
- Sem salvar.
- Sem menu de pausa.
- Sem água.
- O chefe não tem portão: dá para sair da arena (a parede da direita é alta, mas o pulo na parede passa).
- Classes com nome igual a outros projetos: `Player`, `Checkpoint`.
- Lista de toda a biblioteca: [../OBSERVACOES.md](../OBSERVACOES.md).
