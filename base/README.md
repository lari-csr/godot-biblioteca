# base

Esqueleto de jogo para game jams (Godot 4.7, GDScript tipado, renderizador Compatibility para rodar na web).
Uma fase de plataforma curta mostra tudo funcionando: pegue a chave e chegue à porta.

**Para entender o código:** cada pasta tem um `COMO_FUNCIONA.md` curto (`autoloads/`, `ui/`, `game/` e cada pasta de `components/`).

## O que tem

- Menu inicial (Novo jogo, Continuar, Como jogar, Opções, Créditos, Sair), pausa e salvar/carregar
- Botões com textura via Theme + StyleBoxTexture 9-slice (normal, hover, pressionado, desativado e foco)
- Som e leve aumento do botão ao passar o mouse (automático em todos os botões)
- Caixa "Tem certeza?" antes de sair do jogo
- Telas de game over e vitória com "Jogar de novo" e recorde
- Música e efeitos com volumes separados (bus Music e SFX), sons gerados para teste
- Tela cheia, créditos, como jogar
- Teclado e controle em tudo, inclusive nos menus
- Transição com fade entre cenas
- Câmera que segue o jogador e treme
- Inventário simples, checkpoint (salva sozinho), cronômetro e placar
- Vida no HUD em corações (imagens, funcionam também na web)

## Controles

| Ação | Teclado | Controle |
|---|---|---|
| Andar | A/D ou setas | Analógico esquerdo ou D-pad |
| Pular (segure para mais alto) | Espaço, W ou seta para cima | A |
| Pausar | Esc ou P | Start |
| Menus: navegar / escolher / voltar | Setas / Enter ou Espaço / Esc | D-pad ou analógico / A / B |

## Trocar o visual dos botões

Substitua os PNGs em `ui/theme/` mantendo os nomes: `button_normal.png`, `button_hover.png`,
`button_pressed.png`, `button_disabled.png`, `button_focus.png` (contorno desenhado por cima do botão
focado pelo teclado/controle), `slider_grabber_focus.png` (bolinha do slider focado) e `panel.png`
(fundo dos painéis). No slider focado a barra preenchida também fica amarela (`HSlider` > `grabber_area_highlight`
no tema), porque o HSlider não tem estilo de foco próprio.
Se a borda da sua imagem não tiver 12 px, abra `ui/theme/theme.tres` e ajuste `texture_margin_*`
de cada StyleBoxTexture. O tema vale para o projeto todo (Configurações do projeto > GUI > Theme).

O aumento no hover se ajusta no autoload `ButtonFx` (`hover_scale`, `duration`). Os sons dos botões
(`ui_click`, `ui_move`, `ui_hover`) se trocam em `autoloads/audio/audio.tscn`.

Os sons ficam em `sounds/`. Para regerar texturas e sons de teste: `python3 tools/gen_assets.py`.
A música faz loop pela opção de importação (aba Import > Loop Mode: Forward).

## Escala da tela

**Janela e tela cheia:** abre maximizada (Display > Window > Size > Mode = Maximized). F11 (ação `toggle_fullscreen`) liga e desliga a tela cheia pelo autoload `Settings`, que salva a escolha e mantém o botão das opções em sincronia. O jogo é desenhado na resolução da janela, então fica nítido acima de HD (1080p, 4K).

Configuração atual (Projeto > Configurações do Projeto, ative "Avançado"): resolução base **1280 × 720**,
Display > Window > Stretch > **Mode = canvas_items**, **Aspect = expand** e Rendering > Textures >
Canvas Textures > **Default Texture Filter = Nearest**. Assim a tela se adapta a qualquer janela sem barras
pretas, o texto fica nítido e as texturas pequenas (botões, corações) não borram. Na interface, use
âncoras (canto, centro, largura toda) para os elementos acompanharem a janela quando ela não for 16:9.

**Para pixel art** (sprites pequenos, pixels grandes e iguais):

| Configuração | Valor |
|---|---|
| Display > Window > Size > Viewport Width/Height | resolução do seu desenho, ex.: 320 × 180 ou 640 × 360 |
| Display > Window > Size > Window Width/Height Override | tamanho da janela, ex.: 1280 × 720 |
| Display > Window > Stretch > Mode | `viewport` (tudo na grade de pixels) ou `canvas_items` (texto mais liso) |
| Display > Window > Stretch > Aspect | `keep` (barras pretas) ou `expand` (mostra mais do cenário) |
| Display > Window > Stretch > Scale Mode | `integer` (todo pixel com o mesmo tamanho) |
| Rendering > Textures > Canvas Textures > Default Texture Filter | `Nearest` (já está) |
| Rendering > 2D > Snap > Snap 2D Transforms/Vertices to Pixel | ligado (evita tremido) |

Diminua `default_font_size` em `ui/theme/theme.tres` e os `custom_minimum_size` dos botões na mesma
proporção da resolução (em 320 × 180, tudo fica 4× menor), ou use uma fonte pixel art.

**Para arte em alta resolução** (desenhos grandes e lisos):

| Configuração | Valor |
|---|---|
| Display > Window > Size > Viewport Width/Height | 1920 × 1080 (ou manter 1280 × 720) |
| Display > Window > Stretch > Mode / Aspect | `canvas_items` / `expand` (já está) |
| Display > Window > Stretch > Scale Mode | `fractional` (padrão) |
| Rendering > Textures > Canvas Textures > Default Texture Filter | `Linear`; se as imagens aparecem bem menores que o original, ative Mipmaps na importação e use `Linear Mipmap` |

Com filtro Linear as texturas pequenas de exemplo (botões, corações) ficam borradas: troque por imagens
maiores e ajuste `texture_margin_*` no tema.

## Pastas e o que cada uma precisa

| Pasta | O que é | Precisa de |
|---|---|---|
| `autoloads/audio/` | Autoload **Audio**: `play_music()`, `play_sfx()`, `set_volume()`. Cria os buses Music e SFX se não existirem e toca sons de clique/foco em todos os botões. | Autoload `Audio` = `audio.tscn` |
| `autoloads/settings/` | Autoload **Settings**: volumes e tela cheia em `user://settings.cfg`. | Autoload `Settings`, depois de `Audio` |
| `autoloads/save/` | Autoload **Save**: `save_game(dict)`, `load_game()`, `has_save()`, recordes. | Autoload `Save` |
| `autoloads/button_fx/` | Autoload **ButtonFx**: aumenta qualquer `Button` com o mouse em cima (exceto CheckBox/CheckButton). | Autoload `ButtonFx` = `button_fx.gd` |
| `autoloads/transition/` | Autoload **Transition**: `change_scene(caminho)` com fade, `reload_scene()`. | Autoload `Transition` = `transition.tscn` |
| `components/shake_camera/` | `ShakeCamera` (Camera2D): defina `target`, chame `shake(0.0 a 1.0)`. | Nada |
| `components/inventory/` | `Inventory` (nó), `ItemData` (Resource), `InventoryBar` (UI), `ItemPickup` (item no chão). | Camada de colisão do jogador na máscara do `ItemPickup` (camada 2) |
| `components/checkpoint/` | `Checkpoint` (Area2D): sinal `activated`, propriedade `respawn_position`. | Jogador na camada 2 |
| `components/stopwatch/` | `Stopwatch`: cronômetro progressivo ou regressivo, `format_time()`. | Nada |
| `components/hearts/` | `Hearts` (HBoxContainer): defina `max_value` e `value`; corações cheios/vazios com imagens trocáveis e pulso ao perder vida. | Nada |
| `components/score/` | `Score`: `add(pontos)`, sinal `changed`. | Nada |
| `ui/theme/` | Tema e texturas. | — |
| `ui/options/` | Painel de opções reutilizável (`open()`, sinal `closed`). | Autoloads `Settings` e `Audio` |
| `ui/pause/` | Menu de pausa (sinais `save_requested`, `load_requested`). | Ação `pause`, autoloads `Save` e `Transition` |
| `ui/end_screen/` | Tela de fim (`open(texto)`, sinal `play_again_pressed`). Use duas instâncias: game over e vitória. | Autoloads `Audio` e `Transition` |
| `ui/confirm_dialog/` | Caixa "Tem certeza?" reutilizável (`open(texto)`, sinais `confirmed` e `canceled`). Esc/B responde "Não". | Nada |
| `ui/main_menu/`, `ui/info_screen/` | Menu inicial, créditos e como jogar. | Todos os autoloads |
| `game/` | A fase de demonstração (jogador, plataformas, espinhos, moedas, porta). | Ações `move_left`, `move_right`, `jump`, `pause` |

**Input Map:** `move_left`, `move_right`, `jump`, `pause` (teclado + controle). Os menus usam as ações
padrão `ui_*`, que já aceitam controle. Para recriar as ações em outro projeto:
`godot --headless --path . -s res://tools/setup_input.gd`.

**Camadas de colisão (2D):** 1 = mundo, 2 = jogador. Áreas (moeda, item, checkpoint, espinho, porta)
ficam sem camada e com máscara 2.

**Como copiar uma mecânica:** copie a pasta para o seu projeto (mesmo caminho, ou ajuste os caminhos
nas cenas), adicione os autoloads/ações listados acima e instancie a cena ou adicione o script a um nó.

## Como funciona

Resumo por mecânica. Detalhes no `COMO_FUNCIONA.md` de cada pasta.

### Autoloads (`autoloads/`)
São globais: qualquer cena chama pelo nome. Ordem na lista: `Audio`, `Settings`, `Save`, `Transition`, `ButtonFx`.
- **Audio** (`audio.tscn`):
  - No `_ready`, cria os buses `Music` e `SFX` se faltarem.
  - Ouve `node_added` da árvore: todo `Button` novo ganha som de clique, de foco e de hover.
  - `play_sfx()` usa 8 `AudioStreamPlayer` em rodízio.
- **Settings:**
  - Lê `user://settings.cfg` ao abrir e aplica volumes e tela cheia (chama `Audio`, por isso vem depois dele).
  - Cada `set_*()` aplica e salva na hora.
- **Save:**
  - `save_game(dict)` grava em `user://save.dat`; recordes ficam em `user://records.cfg`.
  - "Continuar" marca `load_requested`; a fase lê com `consume_load_request()`.
- **Transition:**
  - `change_scene()`: fade para preto → troca a cena → fade de volta → sinal `finished`.
  - Bloqueia o mouse durante o fade.
- **ButtonFx:** também ouve `node_added` e aumenta o botão no `mouse_entered` com um Tween.

### Componentes (`components/`)
- **Checkpoint** (`Area2D`, máscara 2):
  1. O jogador entra → `activate()` → bandeira muda de cor → sinal `activated(checkpoint)`.
  2. A fase guarda `respawn_position` e desativa o anterior.
- **Inventário:**
  1. `ItemPickup` (`Area2D`) → sinal `collected` → `Inventory.add_item()`.
  2. O `Inventory` emite `item_added` e `changed`.
  3. A `InventoryBar` redesenha.
  4. `to_save()` e `from_save()` guardam caminho + quantidade.
- **Score:** `add()` → sinal `changed(pontos)`.
- **Stopwatch:** soma o tempo no `_process` → sinal `tick` todo frame; no modo regressivo, `timeout` no zero.
- **Hearts** (`HBoxContainer`, `@tool`): `max_value` cria os `TextureRect`; `value` troca a imagem e o coração perdido pulsa.
- **ShakeCamera** (`Camera2D`):
  - Segue o alvo com `lerp` e `look_ahead`.
  - `shake()` soma trauma; o tremor usa trauma² com `FastNoiseLite`.

### Telas (`ui/`)
- **Menu inicial:**
  - Botões → `Transition.change_scene()`.
  - "Continuar" só fica ativo com `Save.has_save()`.
  - "Sair" abre o `ConfirmDialog`.
- **Pausa** (`CanvasLayer` em `PROCESS_MODE_ALWAYS`):
  - A ação `pause` liga e desliga `get_tree().paused`.
  - Salvar e Carregar só emitem `save_requested` e `load_requested`; quem salva é a fase.
- **Opções:** `open()` → sliders e check chamam `Settings` → sinal `closed`.
- **EndScreen:** `open(texto)` pausa o jogo → sinal `play_again_pressed`.
- **ConfirmDialog:** `open(texto)` → sinais `confirmed` ou `canceled` (Esc = não).
- **Foco:** toda tela faz `grab_focus()` num botão ao abrir, para teclado e controle funcionarem.

### Fase de demonstração (`game/`)
- **Jogador** (`CharacterBody2D`): coyote time, jump buffer, pulo variável. Sinais `jumped` e `hurt_taken`.
- **A fase liga** (`level.gd`):
  - `coin.collected` → `Score.add()`.
  - `pickup.collected` → inventário.
  - `checkpoint.activated` → novo ponto de renascer + salva sozinho.
  - `hurt_taken` → perde vida → volta ao checkpoint ou abre o game over.
  - `goal.reached` com a chave → vitória + recorde.
  - `save_requested` / `load_requested` → `Save`.

## Exportar para a web e publicar no itch.io

1. Instale os modelos de exportação **da mesma versão do seu Godot**: Editor > Gerenciar Modelos de
   Exportação > Baixar e Instalar.
2. Projeto > Exportar. O preset **Web** já está configurado (sem threads, então não precisa de
   SharedArrayBuffer no itch). Clique em **Exportar Projeto** e salve em `build/web/index.html`
   (deixe "Exportar com Depuração" desmarcado). Pela linha de comando:
   `godot --headless --export-release "Web" build/web/index.html`
3. Compacte **o conteúdo** da pasta `build/web/` em um `.zip` (o `index.html` deve ficar na raiz do zip,
   não dentro de uma subpasta): `cd build/web && zip -r ../jogo-web.zip .`
4. No itch.io: Dashboard > **Create new project**.
5. Em **Kind of project**, escolha **HTML**.
6. Em **Uploads**, envie o `jogo-web.zip` e marque **This file will be played in the browser**.
7. Em **Embed options**: tamanho do frame **1280 × 720** (ou "Click to launch in fullscreen" para
   celular) e marque **Fullscreen button**. Deixe "SharedArrayBuffer support" desmarcado.
8. Salve como **Draft**, abra a página para testar e, se estiver tudo certo, mude para **Public**.

Para testar no navegador antes de enviar: com os modelos de exportação instalados, clique no botão de
execução remota com o ícone do HTML5 (canto superior direito do editor). Abrir o `index.html` direto pelo
gerenciador de arquivos não funciona: o navegador bloqueia o jogo fora de um servidor.

Dica: o navegador só libera o som depois do primeiro clique ou tecla. O save funciona na web
(fica no armazenamento do navegador). O botão "Sair" some na versão web.

## Teste automático

`godot --headless --path . -s res://tools/smoke_test.gd` roda a fase sozinho e confere moeda, inventário,
checkpoint, save/load, vitória, game over, volumes salvos, pausa, o foco do menu, o hover dos botões e a confirmação ao sair. A pasta `tools/` não entra no jogo exportado.

## Limitações

- Classes com nome igual a outros projetos: `Inventory`, `InventoryBar`, `ItemData`, `Checkpoint`.
- O autoload `Settings` tem o mesmo nome da classe `Settings` do `dialogo/`.
- Lista de toda a biblioteca: [../OBSERVACOES.md](../OBSERVACOES.md).
