# 3d-basico

Mecânicas 3D em Godot 4.7 com GDScript tipado.
- Renderizador **Compatibility**, para exportar para a web.
- Cenário só com CSG e formas simples, sem assets externos.
- Abra e rode (F5): abre o menu inicial (novo jogo, continuar, apagar save).
- A fase de teste tem 11 áreas, cada uma com o nome numa placa 3D amarela.
- Tem som (gerado por código), pausa e save.

**Para entender o código:** cada pasta tem um `COMO_FUNCIONA.md` curto. Comece por `player/` e `camera_rig/`.

| Área | O que tem |
|---|---|
| 1. Rampas | 20° e 35° sobem; 55° escorrega |
| 2. Degraus e pulo | escada de 0,2 m, degrau de 0,3 m (sobe andando) e de 0,5 m (precisa pular), vãos de 2,5 m e 4,5 m (coyote time) |
| 3. Agachar | túnel de 1,3 m: só passa agachado e não levanta embaixo do teto |
| 4. Câmera e paredes | pilares, paredes e marquise: a câmera não atravessa |
| 5. Empurrar e carregar | caixa pesada (empurra), caixas leves e bola (pega e arremessa) |
| 6. Portas, botões, alavancas | porta com E, porta da alavanca, porta da placa de pressão, botão que solta caixa; porta fechada e caixa parada refazem a navegação |
| 7. Plataformas móveis | elevador e plataforma que vai e volta; o jogador vai junto |
| 8. Área de evento | entrar dispara uma chuva de caixas |
| 9. Inimigos | 3 inimigos que patrulham, veem, perseguem (NavigationAgent3D), atacam, pulam no palco (NavigationLink3D) e desviam uns dos outros |
| 10. Tochas, dia e noite | tochas com luz e fogo, poeira no ar, ciclo dia e noite |
| 11. Câmera: tremor e balanço | piso que faz tremer, balanço da cabeça na 1ª pessoa |

## Controles

| Ação | Teclado e mouse | Controle |
|---|---|---|
| Andar | WASD / setas | analógico esquerdo |
| Girar a câmera | mouse (3ª pessoa: segure o botão direito) | analógico direito |
| Pular (segurar = mais alto) | Espaço | A |
| Correr / agachar | Shift / Ctrl ou C | LB ou L3 / B |
| Interagir, pegar, soltar | E | X |
| Atacar / arremessar o que carrega | clique esquerdo ou F | RB ou RT |
| 1ª ↔ 3ª pessoa | V | Y |
| Balanço da cabeça (liga/desliga) | B | |
| Pular 3 horas | T | Back |
| Pausa (continuar, salvar, carregar, menu) | Esc | Start |
| Soltar o mouse (clique prende de novo) | Alt | |

## Pastas

Copie a pasta e as que ela precisa.

| Pasta | O que é | Precisa de |
|---|---|---|
| `player/` | `Player3D`: anda relativo à câmera, pulo (coyote, buffer, queda pesada), correr, agachar, degraus, empurrar, ataque | `camera_rig/`; opcionais: `combat/`, `interaction/` |
| `camera_rig/` | `CameraRig`: órbita com `SpringArm3D`, 1ª/3ª pessoa, mouse preso, `shake()`, balanço da cabeça | nada |
| `interaction/` | `Interactable` (área com `prompt` e sinal `interacted`) e `Interactor` (raio da câmera, pegar, carregar, arremessar) | camada 7 |
| `mechanisms/` | `Door3D`, `Lever`, `WallButton`, `PressurePlate` | `interaction/` |
| `moving_platform/` | `MovingPlatform` (`AnimatableBody3D` que vai e volta) | nada |
| `trigger_area/` | `TriggerArea`: sinal `triggered(body)` quando o jogador entra | jogador no grupo `player` |
| `props/` | caixa leve, caixa pesada, bola (`RigidBody3D`) | nada |
| `combat/` | `Health`, `Hitbox`, `Hurtbox` | camadas 5 e 6 |
| `enemy/` | `Enemy3D`: patrulha, visão, perseguição, ataque | `combat/`, `NavigationRegion3D` na fase |
| `environment/` | `DayNight` (ciclo, liga por `enabled`) e `dust.tscn` (poeira) | nada |
| `torch/` | `Torch`: luz que tremula + fogo (`CPUParticles3D`) | `interaction/` (opcional) |
| `nav_rebake/` | `NavRebaker`: refaz a malha em outra thread quando porta mexe ou caixa para | `NavigationRegion3D` com malha no modo grupo (`navigation_source`) |
| `sfx/` | sons gerados por código; `Sfx.play()` e `Sfx.play_at()` (3D) | autoload `Sfx` |
| `save/` | `SaveGame`: grava e lê um JSON em `user://` | autoload `SaveGame` |
| `menu/` | menu inicial, pausa (`PauseMenu`) e `MenuUI` (peças da interface) | ação `pause`; o menu inicial usa `Sfx` e `SaveGame` |
| `level/` | fase de teste, `level.gd` e HUD | tudo |

Autoloads (só o que é global): `Sfx` (som) e `SaveGame` (save). Quem chama é a fase e o menu inicial; os componentes só emitem sinais e têm `save_state()`/`load_state()`.

## Input Map

- **Movimento e câmera:** `move_left`, `move_right`, `move_forward`, `move_back`, `look_left`, `look_right`, `look_up`, `look_down`.
- **Ações:** `jump`, `run`, `crouch`, `interact`, `attack`, `toggle_view`, `toggle_bob`, `skip_time`, `release_mouse`, `pause`.
- Para recriar: `godot --headless --path . -s res://tools/setup_input.gd`.

## Camadas

| Camada física | Nome | Quem está nela | Quem procura nela |
|---|---|---|---|
| 1 | mundo | CSG, portas, plataformas, tochas | todos os corpos, `SpringArm3D`, visão do inimigo, raio de interação |
| 2 | jogador | jogador | inimigo, caixas, placa de pressão, `TriggerArea` |
| 3 | inimigo | inimigos | jogador, caixas |
| 4 | objetos | caixas e bola | jogador, inimigo, placa, raio de interação |
| 5 | hurtbox_jogador | `Hurtbox` do jogador | `Hitbox` do inimigo |
| 6 | hurtbox_inimigo | `Hurtbox` do inimigo | `Hitbox` do jogador |
| 7 | interacao | `Interactable` | raio do `Interactor` |

- **Camada visual 2 (`corpo_jogador`):** o corpo do jogador. A câmera a esconde na 1ª pessoa.

## Como funciona

Resumo. Detalhes no `COMO_FUNCIONA.md` de cada pasta.

### Personagem (`player/`)
- **Direção:** o input é girado pelo ângulo horizontal da câmera, `Basis(Vector3.UP, yaw) * Vector3(x, 0, y)`.
- **Giro:** o modelo vira com `lerp_angle(atual, atan2(-x, -z), 1 - exp(-turn_speed * delta))`.
- **Pulo:**
  - velocidade e gravidade saem de `jump_height`, `time_to_peak` e `time_to_land`;
  - caindo ou soltando cedo, a gravidade é maior;
  - coyote time e buffer de 0,12 s.
- **Rampas:** só `floor_max_angle`, `floor_snap_length`, `floor_constant_speed` e `floor_stop_on_slope`.
- **Degraus:** bateu numa parede baixa? `test_move` em 3 passos: sobe, avança e desce. Achou chão → sobe.
- **Agachar:** a cápsula diminui; só levanta se `test_move` para cima estiver livre.
- **Empurrar:** depois do `move_and_slide`, impulso nas `RigidBody3D` batidas (mais pesada = mais lenta).

### Câmera (`camera_rig/`)
- `Yaw` → `Pitch` → `SpringArm3D` → `Camera3D`; o rig é `top_level` e segue um `Marker3D` nos olhos.
- **1ª pessoa:**
  - `spring_length` vai a 0;
  - mouse preso;
  - o corpo some pelo `cull_mask`.
- **Tremor:** ruído × trauma² em `h_offset`, `v_offset` e roll.
  - O jogador chama `shake()` ao levar dano ou cair de alto.
- **Balanço:** seno no `v_offset` conforme a velocidade do alvo.

### Interação (`interaction/`, `mechanisms/`)
- **Raio:** `intersect_ray` da câmera para a frente.
  - Vale se o ponto estiver a até 2,5 m dos olhos.
  - Acha `Interactable` (áreas) ou `RigidBody3D` do grupo `carregavel`.
- **Carregar:** `linear_velocity` puxa o objeto para a frente da câmera; o clique arremessa.
- **Mecanismos:** só emitem sinais; a fase liga cada um na porta (`set_open`).
  - Portas e plataformas são `AnimatableBody3D` movidos por tween em modo física.

### Inimigos (`enemy/`, `combat/`)
- `enum` com 5 estados e `match`; não usa máquina de estados separada.
- **Visão:** distância + ângulo + raio até o jogador.
- **Caminho:** `NavigationAgent3D` numa malha assada pelo gerador da fase.
- **Golpe:** `Hitbox` → `Hurtbox` → `Health`, os mesmos componentes do jogador.
- **Pulo:** o caminho passa por um `NavigationLink3D` → `link_reached` → pulo balístico até a saída.
  - Reforço: próximo ponto do caminho bem mais alto e perto → pula também.
- **Desvio:** `avoidance_enabled` no agente; usa a velocidade de `velocity_computed`.
  - Travou de frente com outro: pede um pouco para a direita (`keep_right_angle`).

### Navegação que se refaz (`nav_rebake/`)
- A malha lê só o grupo `navigation_source`: chão e paredes (CSG), folhas das portas e caixas.
- Caixa: `NavigationObstacle3D` com `affect_navigation_mesh` (entra na malha) e `avoidance_enabled` (desvio enquanto anda).
- Porta abriu/fechou ou caixa dormiu → `NavRebaker.request()` → `bake_navigation_mesh(true)` em outra thread.
- Se a malha nova sair vazia (cenário montando), volta a anterior e tenta de novo.

### Som, pausa e save (`sfx/`, `menu/`, `save/`)
- **Som:** a fase liga os sinais aos sons em `_connect_sounds()`. Objetos no mundo usam `play_at` (mais baixo longe).
- **Pausa:** `PauseMenu` roda com `PROCESS_MODE_ALWAYS`, pausa a árvore e solta o mouse.
- **Save:**
  1. A fase junta `save_state()` de todo nó que tem esse método (jogador, portas, alavanca, tochas, inimigos, hora).
  2. Junta a posição das `RigidBody3D` e das caixas criadas.
  3. `SaveGame.write()` grava com `JSON.from_native` (guarda `Vector3`, `Transform3D`).
  4. Carregar abre a cena de novo e a fase aplica `load_state()` no `_ready` (inimigo derrotado some).

### Ambiente (`environment/`, `torch/`)
- `WorldEnvironment`: céu procedural, névoa, Filmic e luz ambiente por cor.
- **Ciclo dia e noite:**
  - gira o sol e a lua;
  - mistura as cores do céu, névoa e luz ambiente pela altura do sol.
- **Tochas:** `OmniLight3D` com ruído e fogo em `CPUParticles3D`, com textura radial gerada em código.

## 2D × 3D no Godot (o que muda neste projeto)

| Assunto | 2D | 3D (aqui) |
|---|---|---|
| Nós | `Node2D`, `CharacterBody2D`, `Area2D`, `Camera2D` | `Node3D`, `CharacterBody3D`, `Area3D`, `Camera3D` (mesma lógica, outro nome) |
| Unidade | pixels | metros (pulo de 1,3 m, degrau de 0,2 m) |
| Eixo Y | **para baixo** (gravidade soma em `velocity.y`) | **para cima** (`velocity.y -= g`). Frente = **-Z** |
| Rotação | um número (`rotation`) | 3 eixos. Aqui só `rotation.y` (yaw) e `rotation.x` (pitch), separados em dois nós para não misturar |
| Direção de andar | input direto na tela | input girado pela câmera (`Basis(UP, yaw)`) |
| Câmera | `Camera2D` segue e pronto | precisa de um rig (yaw, pitch e braço) e de `SpringArm3D` para não entrar na parede |
| Chão | plataformas finas, poucas rampas | rampas e degraus viram problema: `floor_*` + código de degrau |
| Visual | `Sprite2D` / `Polygon2D` aparecem sem luz | malha + material + **luz**; sem luz fica preto. Sombra, céu e tonemap no `Environment` |
| Ordem de desenho | `z_index`, Y-sort | buffer de profundidade (automático) |
| Esconder coisas da câmera | `visibility_layer` / `CanvasLayer` | camadas visuais + `cull_mask` (corpo some na 1ª pessoa) |
| Texto no mundo | `Label` | `Label3D` com billboard |
| HUD | `CanvasLayer` | igual: `CanvasLayer` desenha o 2D por cima do 3D |
| Mouse | quase sempre livre | olhar com o mouse: `MOUSE_MODE_CAPTURED` e `screen_relative` |
| Raio | `PhysicsRayQueryParameters2D` | `PhysicsRayQueryParameters3D`, mesma ideia |
| Navegação | polígono ou TileMap | `NavigationRegion3D` assa a malha a partir da geometria (no gerador) |
| Partículas | pontos ou texturas 2D | precisam de malha (quad) + material em billboard |
| Física | motor 2D do Godot | Jolt, escolhido em `physics/3d/physics_engine` |
| Cenário | TileMap | CSG (caixas, cilindros, polígonos extrudados) com `use_collision` |

## Ferramentas (`tools/`)

Rode na ordem, na pasta do projeto, com `godot --headless --path . -s res://tools/ARQUIVO.gd`:
1. `setup_input.gd`: Input Map, nomes das camadas, autoloads e cena inicial.
2. `build_scenes.gd`: cenas de cada pasta.
3. `build_level.gd`: fase de teste e malha de navegação.
4. `smoke_test.gd`: simula os controles e confere 102 itens. Sai com código 1 se algo falhar.

Depois de criar um `class_name` novo, rode antes `godot --headless --path . --import`.

## Janela e tela cheia

- Abre maximizada (Display > Window > Size > Mode = Maximized).
- **F11** liga e desliga a tela cheia: autoload `ScreenMode` (`screen_mode/`), ação `toggle_fullscreen`. Se a ação faltar, ele mesmo cria.
- O jogo é desenhado na resolução da janela (`canvas_items`), então fica nítido acima de HD (1080p, 1440p, 4K). O tamanho do `viewport` é só a base das posições e do HUD.
- A janela maximizada raramente é 16:9: sobra espaço dos lados, que mostra mais do cenário (`aspect = expand`).

## Limitações

- **Degrau:** a subida é um teleporte curto (pode dar um "pulinho" visual). Só sobe no chão, até `step_height`.
- **Navegação:**
  - plataformas móveis não entram nela: o inimigo não sabe usar o elevador;
  - a malha só se refaz quando a caixa para; enquanto rola, os inimigos só desviam;
  - na primeira refeita o Godot avisa que leu malhas visuais (aviso de desempenho, uma vez).
- **Inimigos:**
  - só pulam onde há `NavigationLink3D` (não pulam vãos sozinhos);
  - o aviso do golpe é só uma pausa, sem efeito visual.
- **Save:** um arquivo só; plataformas móveis e o objeto na mão não são salvos.
- **Portas:** abrem sempre para o mesmo lado e podem bater no jogador.
- **Carregar:** o objeto gira solto; uma caixa presa atrás de uma parede é solta sozinha.
- **Câmera:**
  - sem interpolação de física: em monitor acima de 60 Hz pode tremer um pouco;
  - sem ombro (a mira da 3ª pessoa passa por cima da cabeça).
- **Ambiente:** a noite não tem estrelas nem disco da lua; o céu é só `ProceduralSkyMaterial`.
- **Na web:** o navegador só prende o mouse depois de um clique.
- **Som:** só bipes gerados por código; sem música.
- Lista de toda a biblioteca: [../OBSERVACOES.md](../OBSERVACOES.md).
