# Biblioteca de mecânicas em Godot

Cada pasta é um projeto Godot 4.7 independente, em GDScript tipado e só com formas simples. Para usar uma mecânica, copie a pasta dela e as pastas de que ela depende (seção 3).

Cada projeto tem um `README.md` com uma seção **"Como funciona"** e um `COMO_FUNCIONA.md` em cada pasta de mecânica.

**O que falta e o que dá conflito ao juntar projetos:** veja [OBSERVACOES.md](OBSERVACOES.md) (resumo na parte 5 abaixo).

## 1. Projetos

| Projeto | Tipo de jogo | O que tem |
|---|---|---|
| [3d-basico/](3d-basico/) | 3D em terceira e primeira pessoa (web) | personagem com câmera SpringArm, pulo, degraus, física (empurrar, carregar, arremessar), portas e alavancas, plataformas, inimigos com navegação, dia e noite, tochas |
| [acao/](acao/) | tiro em arena, visto de cima | armas em Resource, tiros sem nós, inimigos e ondas, moedas com ímã, melhorias entre ondas |
| [base/](base/) | esqueleto para game jam | menu, pausa, opções, salvar, fade, sons com buses, checkpoint, inventário, exportar para a web |
| [cartas/](cartas/) | jogo de cartas | carta, mão em leque, arrastar e mirar, pilhas, turnos, efeitos em fila; demos de batalha, comparar e montar baralho |
| [clicker/](clicker/) | incremental | números enormes, geradores, prestígio, ganho offline, conquistas, combo e bônus |
| [dialogo/](dialogo/) | diálogo e quiz | falas em JSON com escolhas e variáveis, digitação, voz, retratos, histórico, pt/en, quiz |
| [plataforma/](plataforma/) | plataforma de lado | pulo completo (coyote, buffer, duplo, parede, dash), escada, molas, plataformas, inimigo |
| [point-and-click/](point-and-click/) | aventura de apontar e clicar | hotspots, andar com A*, inventário com combinar, closes, cadeado, objetos escondidos |
| [puzzle/](puzzle/) | 8 minijogos de puzzle | base comum (fases, estrelas, desfazer), memória, sequência, luzes, sokoban, 15, canos, combinar 3, encaixe |
| [rpg/](rpg/) | RPG numa vila | atributos e nível, inventário em grade, equipamento, loja, forja, habilidades, missões, rotina, salvar |
| [rigging-2d/](rigging-2d/) | rig 2D procedural (boneco de esqueleto) | `Skeleton2D` e `Bone2D`, poses com transição suave, caminhada e aceno por código, IK nativa em braços e pernas, articulações e alvos editáveis na tela |
| [shoot-them-up/](shoot-them-up/) | shoot 'em up com a tela rolando (vertical ou horizontal) | nave com foco e raspão, níveis de tiro, laser e míssil, ajudantes, formações em Path2D, roteiro da fase, padrões de tiro em Resource, milhares de tiros, chefe com fases e partes |
| [top-down/](top-down/) | ação e aventura de cima, em salas | combate (combo, parry, stamina, habilidades), status, furtividade, chefe, aliado, masmorra aleatória |
| [tower-defense/](tower-defense/) | defesa de torres | grade de construção, labirinto com A*, torres e inimigos em Resource, ondas, chamar cedo |

## 2. Busca rápida (A–Z)

| Mecânica | Onde |
|---|---|
| Afinidade com personagens | [dialogo/dialogue/](dialogo/dialogue/) |
| Agachar (3D) | [3d-basico/player/](3d-basico/player/) |
| Ajudantes que seguem a nave e atiram | [shoot-them-up/wingman/](shoot-them-up/wingman/) |
| Alavanca, botão e placa de pressão (3D) | [3d-basico/mechanisms/](3d-basico/mechanisms/) |
| Aliado que segue e luta | [top-down/ally/](top-down/ally/) |
| Andar até o clique (A*, perspectiva) | [point-and-click/walk/](point-and-click/walk/) |
| Animação procedural (caminhada, aceno, por código) | [rigging-2d/rig/](rigging-2d/rig/) + [rigging-2d/characters/humanoid/](rigging-2d/characters/humanoid/) |
| Área para soltar carta | [cartas/drop_zone/](cartas/drop_zone/) |
| Área que dispara evento (3D) | [3d-basico/trigger_area/](3d-basico/trigger_area/) |
| Arena com paredes | [acao/arena/](acao/arena/) |
| Armas (munição, recarga, espalhamento) | [acao/weapons/](acao/weapons/) |
| Ataque pelas costas | [top-down/stealth/](top-down/stealth/) + [top-down/enemy/](top-down/enemy/) |
| Atributos, XP e nível | [rpg/stats/](rpg/stats/) |
| Balanço da cabeça (1ª pessoa) | [3d-basico/camera_rig/](3d-basico/camera_rig/) |
| Baralho salvo | [cartas/deck/](cartas/deck/) |
| Baralho, descarte e embaralhar | [cartas/piles/](cartas/piles/) |
| Barulho que atrai inimigos | [top-down/stealth/](top-down/stealth/) |
| Barra de vida do chefe dividida em fases | [shoot-them-up/boss/](shoot-them-up/boss/) + [shoot-them-up/level/](shoot-them-up/level/) |
| Base com vidas e estrelas | [tower-defense/map/](tower-defense/map/) |
| Baú | [top-down/chest/](top-down/chest/), [rpg/world/](rpg/world/) |
| Bloqueio e parry | [top-down/player/](top-down/player/) |
| Bomba que apaga os tiros | [shoot-them-up/ship/](shoot-them-up/ship/) + [shoot-them-up/level/](shoot-them-up/level/) |
| Bônus aleatório na tela | [clicker/events/](clicker/events/) |
| Botão de chão | [top-down/floor_button/](top-down/floor_button/) |
| Buraco | [top-down/pit/](top-down/pit/) |
| Cadeado com senha | [point-and-click/keypad/](point-and-click/keypad/) |
| Caixa "Tem certeza?" | [base/ui/confirm_dialog/](base/ui/confirm_dialog/) |
| Caixa de diálogo e balão | [dialogo/views/](dialogo/views/) |
| Caixa empurrável | [top-down/crate/](top-down/crate/) |
| Caixas com física (empurrar, pegar, arremessar) | [3d-basico/props/](3d-basico/props/) + [3d-basico/interaction/](3d-basico/interaction/) |
| Câmera 3D (órbita, SpringArm, 1ª/3ª pessoa) | [3d-basico/camera_rig/](3d-basico/camera_rig/) |
| Câmera com limites que olha à frente | [plataforma/camera/](plataforma/camera/) |
| Câmera com tremor (trauma) | [base/components/shake_camera/](base/components/shake_camera/) |
| Câmera lenta curta | [shoot-them-up/fx/](shoot-them-up/fx/) |
| Câmera por sala | [top-down/room_camera/](top-down/room_camera/) |
| Câmera que se adianta para a mira | [acao/camera/](acao/camera/) |
| Canos (puzzle) | [puzzle/pipes/](puzzle/pipes/) |
| Carta (dados, virar, brilho) | [cartas/card/](cartas/card/) |
| Carteira e dinheiro | [rpg/economy/](rpg/economy/), [tower-defense/build/](tower-defense/build/) |
| Checkpoint | [base/components/checkpoint/](base/components/checkpoint/), [plataforma/checkpoint/](plataforma/checkpoint/) |
| Chefe com fases | [top-down/boss/](top-down/boss/), plataforma (pulos e tiros): [plataforma/boss/](plataforma/boss/), shmup (tempo limite, partes que quebram): [shoot-them-up/boss/](shoot-them-up/boss/) |
| Close (ver de perto) | [point-and-click/room/](point-and-click/room/) |
| Combinar 3 | [puzzle/match3/](puzzle/match3/) |
| Combinar itens | [point-and-click/inventory/](point-and-click/inventory/) |
| Combo de cliques | [clicker/events/](clicker/events/) |
| Combo de golpes | [top-down/player/](top-down/player/) |
| Comparar atributos (cartas) | [cartas/demos/compare/](cartas/demos/compare/) |
| Conquistas | [clicker/achievements/](clicker/achievements/) |
| Construir, melhorar e vender torres | [tower-defense/build/](tower-defense/build/) |
| Corações (vida na tela) | [base/components/hearts/](base/components/hearts/) |
| Crafting (forja) | [rpg/economy/](rpg/economy/) |
| Cronômetro | [base/components/stopwatch/](base/components/stopwatch/) |
| Cursor de mira | [acao/crosshair/](acao/crosshair/) |
| Cursor que muda conforme o objeto | [point-and-click/cursor/](point-and-click/cursor/) |
| Dash (plataforma) | [plataforma/player/](plataforma/player/) |
| Dash (tiro) | [acao/player/](acao/player/) |
| Degraus e rampas (3D) | [3d-basico/player/](3d-basico/player/) |
| Desvio entre inimigos (avoidance 3D) | [3d-basico/enemy/](3d-basico/enemy/) |
| Desfazer e refazer | [puzzle/common/history/](puzzle/common/history/) |
| Deslizar e pular na parede | [plataforma/player/](plataforma/player/) |
| Dia e noite | [rpg/game/](rpg/game/) + [rpg/world/](rpg/world/); 3D com sol, céu e névoa: [3d-basico/environment/](3d-basico/environment/) |
| Diálogo em JSON (escolhas, variáveis, eventos) | [dialogo/dialogue/](dialogo/dialogue/) |
| Diário de pistas | [point-and-click/world_state/](point-and-click/world_state/) + [point-and-click/ui/](point-and-click/ui/) |
| Economia de incremental (geradores, prestígio) | [clicker/economy/](clicker/economy/) |
| Efeitos de carta em fila | [cartas/effects/](cartas/effects/) |
| Efeitos de status (ação) | [top-down/status_effects/](top-down/status_effects/) |
| Efeitos de status (RPG) | [rpg/stats/](rpg/stats/) |
| Encaixe (jigsaw) | [puzzle/jigsaw/](puzzle/jigsaw/) |
| Energia por turno | [cartas/turns/](cartas/turns/) |
| Equipamento | [rpg/inventory/](rpg/inventory/) |
| Escada | [plataforma/ladder/](plataforma/ladder/) |
| Escolha com tempo limite | [dialogo/dialogue/](dialogo/dialogue/) + [dialogo/views/](dialogo/views/) |
| Esconderijos (moita, armário) | [top-down/stealth/](top-down/stealth/) |
| Espinhos | [plataforma/spikes/](plataforma/spikes/) |
| Esqueleto 2D (`Skeleton2D`, `Bone2D`, limites por articulação) | [rigging-2d/rig/](rigging-2d/rig/) |
| Esquiva invencível | [top-down/player/](top-down/player/) |
| Estado do mundo (variáveis) | [point-and-click/world_state/](point-and-click/world_state/) |
| Estrelas por fase | [puzzle/common/](puzzle/common/) |
| Exportar para a web (itch.io) | [base/](base/) (README); 3D no Compatibility: [3d-basico/](3d-basico/) |
| Fade entre cenas | [base/autoloads/transition/](base/autoloads/transition/) |
| Fases em texto | [puzzle/common/level/](puzzle/common/level/) |
| Formação de inimigos em Path2D | [shoot-them-up/stage/](shoot-them-up/stage/) + [shoot-them-up/enemies/](shoot-them-up/enemies/) |
| Fundo com paralaxe (camadas que rolam) | [shoot-them-up/scroll/](shoot-them-up/scroll/) |
| Game over e vitória | [base/ui/end_screen/](base/ui/end_screen/) |
| Ganho offline | [clicker/save/](clicker/save/) |
| Grade com cursor (teclado, controle, mouse) | [puzzle/common/grid/](puzzle/common/grid/) |
| Grade de construção | [tower-defense/map/](tower-defense/map/) |
| Habilidades com recarga (ação) | [top-down/skills/](top-down/skills/) |
| Habilidades: árvore, mana e recarga | [rpg/skills/](rpg/skills/) |
| Histórico de falas | [dialogo/history/](dialogo/history/) |
| Hit flash (piscar branco) | [acao/hit_flash/](acao/hit_flash/), [top-down/hit_flash/](top-down/hit_flash/), [shoot-them-up/fx/](shoot-them-up/fx/) |
| Hit stop | [acao/hit_stop/](acao/hit_stop/), [top-down/hit_stop/](top-down/hit_stop/) |
| Hitbox e Hurtbox | [top-down/hitbox/](top-down/hitbox/), 3D: [3d-basico/combat/](3d-basico/combat/) |
| Hotspot (área clicável livre) | [point-and-click/hotspot/](point-and-click/hotspot/) |
| IA de cartas | [cartas/opponent/](cartas/opponent/) |
| Idioma (pt/en) | [dialogo/settings/](dialogo/settings/) + [dialogo/i18n/](dialogo/i18n/) |
| IK 2D (braços e pernas, pé reto no chão) | [rigging-2d/rig/](rigging-2d/rig/) |
| Iluminação por sala e tochas | [top-down/level/](top-down/level/) + [top-down/torch/](top-down/torch/) |
| Imagem gerada por código | [puzzle/common/art/](puzzle/common/art/) |
| Inimigo com nível e spawner | [rpg/combat/](rpg/combat/) |
| Inimigo que anda e vira na beirada | [plataforma/enemy_walker/](plataforma/enemy_walker/) |
| Inimigo que atira (plataforma) | [plataforma/enemy_shooter/](plataforma/enemy_shooter/) + [plataforma/projectile/](plataforma/projectile/) |
| Inimigo que foge | [top-down/enemy/](top-down/enemy/) |
| Inimigos com visão e navegação | [top-down/enemy/](top-down/enemy/), 3D (pula nos `NavigationLink3D`): [3d-basico/enemy/](3d-basico/enemy/) |
| Inimigos de shmup (passa reto, mira, para e atira, torreta, solta item) | [shoot-them-up/enemies/](shoot-them-up/enemies/) |
| Inimigos de tower defense | [tower-defense/enemies/](tower-defense/enemies/) |
| Inimigos em Resource (perseguir, distância, kamikaze) | [acao/enemies/](acao/enemies/) |
| Interagir (aviso do botão) | [top-down/interactable/](top-down/interactable/), [rpg/world/](rpg/world/) |
| Interagir mirando (raio da câmera) | [3d-basico/interaction/](3d-basico/interaction/) |
| Inventário em grade | [rpg/inventory/](rpg/inventory/) + [rpg/ui/](rpg/ui/) |
| Inventário simples | [base/components/inventory/](base/components/inventory/) |
| Itens com raridade e loot | [rpg/items/](rpg/items/) |
| Itens no chão | [top-down/pickup/](top-down/pickup/), [rpg/items/](rpg/items/) |
| Labirinto de torres (A*) | [tower-defense/map/](tower-defense/map/) |
| Laser contínuo (arma) | [shoot-them-up/weapons/](shoot-them-up/weapons/) |
| Loja | [rpg/economy/](rpg/economy/) |
| Loot ao morrer | [top-down/loot/](top-down/loot/) |
| Lutador (vida, escudo, intenção) | [cartas/fighter/](cartas/fighter/) |
| Luzes (Lights Out) | [puzzle/lights/](puzzle/lights/) |
| Mão de cartas em leque | [cartas/hand/](cartas/hand/) |
| Masmorra aleatória por semente | [top-down/dungeon/](top-down/dungeon/) |
| Melhorias entre ondas | [acao/upgrades/](acao/upgrades/) |
| Memória (pares) | [puzzle/memory/](puzzle/memory/) |
| Menu inicial | [base/ui/main_menu/](base/ui/main_menu/), feito em código: [3d-basico/menu/](3d-basico/menu/) |
| Minimapa | [top-down/dungeon/](top-down/dungeon/) |
| Míssil teleguiado | [shoot-them-up/weapons/](shoot-them-up/weapons/) + [shoot-them-up/bullets/](shoot-them-up/bullets/) |
| Missões e diário | [rpg/quests/](rpg/quests/) |
| Modo foco (lento, mostra a colisão) | [shoot-them-up/ship/](shoot-them-up/ship/) |
| Moeda (plataforma) | [plataforma/coin/](plataforma/coin/) |
| Moedas com ímã e power-ups | [acao/pickups/](acao/pickups/) |
| Mola | [plataforma/spring/](plataforma/spring/) |
| Montar baralho | [cartas/demos/deck_builder/](cartas/demos/deck_builder/) |
| Multiplicador de pontos e recorde | [shoot-them-up/score/](shoot-them-up/score/) |
| Navegação que se refaz (porta, caixa) | [3d-basico/nav_rebake/](3d-basico/nav_rebake/) |
| Nível de tiro e troca de arma por item | [shoot-them-up/weapons/](shoot-them-up/weapons/) + [shoot-them-up/items/](shoot-them-up/items/) |
| NPC para conversar | [dialogo/npc/](dialogo/npc/) |
| Números de dano e partículas | [acao/fx/](acao/fx/) |
| Números enormes (mil, mi, bi) | [clicker/numbers/](clicker/numbers/) |
| Objeto clicável com efeito | [clicker/feel/](clicker/feel/) |
| Objetos escondidos | [point-and-click/hidden_object/](point-and-click/hidden_object/) |
| Ondas (tiro) | [acao/waves/](acao/waves/) |
| Ondas (tower defense) | [tower-defense/waves/](tower-defense/waves/) |
| Opções (volume, tela cheia) | [base/autoloads/settings/](base/autoloads/settings/) + [base/ui/options/](base/ui/options/) |
| Padrões de tiro (reto, mirado, leque, círculo, espiral, onda) | [shoot-them-up/patterns/](shoot-them-up/patterns/) |
| Partículas 3D (fogo, poeira) | [3d-basico/torch/](3d-basico/torch/) + [3d-basico/environment/](3d-basico/environment/) |
| Pausa | [base/ui/pause/](base/ui/pause/), com salvar e carregar: [3d-basico/menu/](3d-basico/menu/) |
| Personagem 3D (andar relativo à câmera) | [3d-basico/player/](3d-basico/player/) |
| Placa com texto | [top-down/sign/](top-down/sign/) |
| Placar | [base/components/score/](base/components/score/) |
| Plataforma móvel | [plataforma/moving_platform/](plataforma/moving_platform/), 3D: [3d-basico/moving_platform/](3d-basico/moving_platform/) |
| Plataforma que cai | [plataforma/falling_platform/](plataforma/falling_platform/) |
| Plataforma vazada (descer) | [plataforma/player/](plataforma/player/) + [plataforma/tiles/](plataforma/tiles/) |
| Porta (botão ou chave) | [top-down/door/](top-down/door/), 3D (gira ou desliza): [3d-basico/mechanisms/](3d-basico/mechanisms/) |
| Porta para interior (fade) | [rpg/world/](rpg/world/) + [rpg/game/](rpg/game/) |
| Poses de personagem com transição suave | [rigging-2d/rig/](rigging-2d/rig/) |
| Projétil simples | [top-down/projectile/](top-down/projectile/) |
| Pulo duplo | [plataforma/player/](plataforma/player/) |
| Pulo variável, coyote time, jump buffer | [plataforma/player/](plataforma/player/), 3D: [3d-basico/player/](3d-basico/player/) |
| Quebra-cabeça de 15 | [puzzle/sliding/](puzzle/sliding/) |
| Quiz | [dialogo/quiz/](dialogo/quiz/) |
| Raspão (graze) | [shoot-them-up/bullets/](shoot-them-up/bullets/) + [shoot-them-up/ship/](shoot-them-up/ship/) |
| Reputação | [rpg/world/](rpg/world/) |
| Retrato com expressões | [dialogo/characters/](dialogo/characters/) |
| Rolagem vertical ou horizontal | [shoot-them-up/playfield/](shoot-them-up/playfield/) |
| Roteiro da fase (linha do tempo) | [shoot-them-up/stage/](shoot-them-up/stage/) |
| Rotina de NPC (relógio) | [rpg/world/](rpg/world/) |
| Salvar e carregar (lista de nós) | [rpg/save/](rpg/save/), 3D com `save_state()`: [3d-basico/save/](3d-basico/save/) |
| Salvar e recordes (autoload) | [base/autoloads/save/](base/autoloads/save/) |
| Salvar progresso de fases | [puzzle/autoloads/progress/](puzzle/autoloads/progress/) |
| Sequência (Genius) | [puzzle/sequence/](puzzle/sequence/) |
| Sokoban | [puzzle/sokoban/](puzzle/sokoban/) |
| Som com buses Music/SFX (arquivos) | [base/autoloads/audio/](base/autoloads/audio/) |
| Sons gerados por código | [tower-defense/sfx/](tower-defense/sfx/), som 3D (`play_at`): [3d-basico/sfx/](3d-basico/sfx/); tiro que não cansa: [shoot-them-up/sfx/](shoot-them-up/sfx/) |
| Squash & stretch, poeira, rastro | [plataforma/player/](plataforma/player/) |
| Stamina | [top-down/stamina/](top-down/stamina/) |
| Suspeita e cone de visão | [top-down/stealth/](top-down/stealth/) |
| Teclas de debug | [clicker/debug/](clicker/debug/) |
| Tela cheia (F11) e janela maximizada | [shoot-them-up/screen_mode/](shoot-them-up/screen_mode/) (igual em todos os projetos); com opção salva: [base/autoloads/settings/](base/autoloads/settings/) |
| Tela de resultado (pontos, raspões, vidas) | [shoot-them-up/level/](shoot-them-up/level/) |
| Texto digitando (pausas, BBCode) | [dialogo/text/](dialogo/text/) |
| Texto flutuante | [top-down/fx/](top-down/fx/), [cartas/fx/](cartas/fx/), [clicker/feel/](clicker/feel/) |
| Tiros reaproveitados (pool) | [acao/bullets/](acao/bullets/), milhares sem física: [shoot-them-up/bullets/](shoot-them-up/bullets/) |
| Tochas com luz e fogo (3D) | [3d-basico/torch/](3d-basico/torch/) |
| Torres (alvo, área, gelo, laser, suporte) | [tower-defense/towers/](tower-defense/towers/) |
| Troca de sala | [top-down/level/](top-down/level/) + [top-down/room/](top-down/room/) |
| Turnos com fases | [cartas/turns/](cartas/turns/) |
| Vaso e mato que quebram | [top-down/breakable/](top-down/breakable/) |
| Velocidade 1x/2x/3x | [tower-defense/game/](tower-defense/game/) |
| Vida (Health) | [top-down/health/](top-down/health/), [acao/health/](acao/health/) |
| Visual novel | [dialogo/demos/vn/](dialogo/demos/vn/) |
| Voz em bipes | [dialogo/voice/](dialogo/voice/) |

## 3. O que cada mecânica precisa

"—" = nada. Ao copiar, rode o `tools/setup_input.gd` do projeto para criar as ações, ou crie à mão.

Todos os projetos abrem maximizados e têm F11 para tela cheia: autoload `ScreenMode` (`screen_mode/`, não precisa de nada) e ação `toggle_fullscreen`. No `base`, quem faz isso é o `Settings`.

### 3d-basico
Camadas físicas: 1 mundo, 2 jogador, 3 inimigo, 4 objetos, 5 hurtbox_jogador, 6 hurtbox_inimigo, 7 interacao. Camada visual 2: corpo do jogador. Autoloads `Sfx` e `SaveGame` (só a fase e o menu usam).

| Pasta | Input Map | Camadas | Outras pastas |
|---|---|---|---|
| [camera_rig/](3d-basico/camera_rig/) | `look_*`, `toggle_view`, `toggle_bob`, `release_mouse` | braço procura a 1; visual 2 | — |
| [player/](3d-basico/player/) | `move_left`, `move_right`, `move_forward`, `move_back`, `jump`, `run`, `crouch`, `attack` | 2 (colide com 1, 3, 4) | `camera_rig/`; opcionais `combat/`, `interaction/` |
| [interaction/](3d-basico/interaction/) | `interact`, `attack` | `Interactable` na 7; raio procura 1, 4, 7 | carregáveis no grupo `carregavel` |
| [mechanisms/](3d-basico/mechanisms/) | — | portas na 1; placa procura 2 e 4 | `interaction/` |
| [moving_platform/](3d-basico/moving_platform/), [environment/](3d-basico/environment/), [props/](3d-basico/props/) | — | plataforma na 1; objetos na 4 | — |
| [trigger_area/](3d-basico/trigger_area/) | — | procura 2 | jogador no grupo `player` |
| [combat/](3d-basico/combat/) | — | 5 e 6 | — |
| [enemy/](3d-basico/enemy/) | — | 3 (colide com 1, 2, 3, 4) | `combat/`; `NavigationRegion3D` na fase; `NavigationLink3D` para pular |
| [nav_rebake/](3d-basico/nav_rebake/) | — | — | malha no modo grupo `navigation_source` |
| [sfx/](3d-basico/sfx/), [save/](3d-basico/save/) | — | — | autoloads `Sfx`, `SaveGame` |
| [menu/](3d-basico/menu/) | `pause` | — | menu inicial: `Sfx`, `SaveGame` |
| [torch/](3d-basico/torch/) | — | 1 | `interaction/` (opcional) |
| [level/](3d-basico/level/) | `skip_time`, `pause` | todas | tudo; autoloads `Sfx`, `SaveGame` |

### acao
Camadas: 1 mundo, 2 jogador, 3 inimigo. Autoload `Sfx` (só a fase usa).

| Pasta | Input Map | Camadas | Outras pastas |
|---|---|---|---|
| [health/](acao/health/), [hit_flash/](acao/hit_flash/), [hit_stop/](acao/hit_stop/), [fx/](acao/fx/), [upgrades/](acao/upgrades/) | — | — | — |
| [bullets/](acao/bullets/) | — | máscara pelo `hit_mask` da arma | alvo com `take_hit()` |
| [weapons/](acao/weapons/) | — | — | `bullets/` |
| [enemies/](acao/enemies/) | — | 3 (colide com 1 e 3) | `health/`, `hit_flash/`, `weapons/`, `bullets/` |
| [waves/](acao/waves/) | — | 1 (ponto livre) | `enemies/` |
| [pickups/](acao/pickups/) | — | — | quem pega: `collect()` e `magnet_radius` |
| [camera/](acao/camera/), [crosshair/](acao/crosshair/) | — | — | alvo com `aim_point` |
| [arena/](acao/arena/) | — | 1 | — |
| [player/](acao/player/) | `move_*`, `aim_*`, `shoot`, `dash`, `reload`, `next_weapon`, `prev_weapon`, `weapon_1`–`weapon_4` | 2 (colide com 1) | `health/`, `weapons/`, `bullets/`, `pickups/`, `upgrades/` |

### base
Camadas: 1 mundo, 2 jogador. Autoloads, nesta ordem: `Audio`, `Settings`, `Save`, `Transition`, `ButtonFx`.

| Pasta | Input Map | Camadas | Autoload / outras pastas |
|---|---|---|---|
| [autoloads/audio/](base/autoloads/audio/) | — | — | autoload `Audio` |
| [autoloads/settings/](base/autoloads/settings/) | — | — | autoload `Settings`, depois de `Audio` |
| [autoloads/save/](base/autoloads/save/), [autoloads/transition/](base/autoloads/transition/), [autoloads/button_fx/](base/autoloads/button_fx/) | — | — | o próprio autoload |
| [components/checkpoint/](base/components/checkpoint/), [components/inventory/](base/components/inventory/) | — | jogador na 2 | — |
| [components/score/](base/components/score/), [components/stopwatch/](base/components/stopwatch/), [components/hearts/](base/components/hearts/), [components/shake_camera/](base/components/shake_camera/) | — | — | — |
| [ui/options/](base/ui/options/) | — | — | `Settings`, `Audio` |
| [ui/pause/](base/ui/pause/) | `pause` | — | `Save`, `Transition` |
| [ui/end_screen/](base/ui/end_screen/) | — | — | `Audio`, `Transition` |
| [ui/confirm_dialog/](base/ui/confirm_dialog/) | — | — | — |
| [ui/main_menu/](base/ui/main_menu/), [ui/info_screen/](base/ui/info_screen/) | `ui_*` (padrão) | — | todos os autoloads |
| [game/](base/game/) | `move_left`, `move_right`, `jump`, `pause` | 1, 2 | `components/`, `ui/` |

### cartas
Sem camadas de colisão. Autoload `Sfx` só nas demos.

| Pasta | Input Map | Outras pastas |
|---|---|---|
| [card/](cartas/card/) | — | `effects/` |
| [effects/](cartas/effects/) | — | `card/`; alvo com `take_damage`, `heal`, `add_block` |
| [drop_zone/](cartas/drop_zone/), [fighter/](cartas/fighter/), [deck/](cartas/deck/) | — | `card/` |
| [hand/](cartas/hand/) | `nav_left`, `nav_right`, `confirm`, `cancel` | `card/`, `drop_zone/` |
| [piles/](cartas/piles/) | `nav_*`, `confirm`, `cancel`, `view_discard` | `card/` |
| [turns/](cartas/turns/), [fx/](cartas/fx/) | — | — |
| [opponent/](cartas/opponent/) | — | `card/`, `effects/` |
| [sfx/](cartas/sfx/) | — | autoload `Sfx` |
| [demos/](cartas/demos/) | + `end_turn`, `debug_draw` | tudo |

### clicker
Sem camadas. Autoload `Sfx` só em `game/`.

| Pasta | Input Map | Outras pastas |
|---|---|---|
| [numbers/](clicker/numbers/), [feel/](clicker/feel/) | — | — |
| [economy/](clicker/economy/) | — | `numbers/` |
| [save/](clicker/save/), [achievements/](clicker/achievements/), [ui/](clicker/ui/) | — | `economy/` (+ `numbers/`) |
| [events/](clicker/events/) | — | `numbers/` |
| [debug/](clicker/debug/) | `debug_speed`, `debug_points`, `debug_offline`, `debug_bonus` | `economy/`, `save/`, `events/` |
| [game/](clicker/game/) | `click_main`, `buy_amount` | tudo; autoload `Sfx` |

### dialogo
Camadas (só o mapa): 1 mundo, 2 jogador. Autoload `Sfx` só nas demos.

| Pasta | Input Map | Outras pastas |
|---|---|---|
| [settings/](dialogo/settings/), [i18n/](dialogo/i18n/), [characters/](dialogo/characters/), [text/](dialogo/text/) | — | — |
| [voice/](dialogo/voice/) | — | `characters/` |
| [dialogue/](dialogo/dialogue/) | — | `characters/`, `text/`, `settings/` |
| [views/](dialogo/views/) | `confirm`, `interact`, `nav_up`, `nav_down`, `auto_advance`, `skip`, `history` | `dialogue/`, `voice/` |
| [history/](dialogo/history/) | `history`, `cancel` | — |
| [debug/](dialogo/debug/) | `debug_vars` | `dialogue/` |
| [npc/](dialogo/npc/) | `interact` (o mapa usa `move_*`) | `characters/`; jogador na camada 2 e no grupo `player` |
| [quiz/](dialogo/quiz/) | `cancel` | `settings/` |

### plataforma
Camadas: 1 mundo, 2 jogador, 3 plataforma vazada, 4 inimigo, 5 escada. Autoload `Sfx` (só a fase usa).

| Pasta | Input Map | Camadas | Outras pastas |
|---|---|---|---|
| [player/](plataforma/player/) | `move_left`, `move_right`, `move_up`, `move_down`, `jump`, `dash` | 2 (máscara 1 + 3) | escada na 5 |
| [camera/](plataforma/camera/), [tiles/](plataforma/tiles/), [moving_platform/](plataforma/moving_platform/) | — | vazada na 3 | — |
| [ladder/](plataforma/ladder/) | — | 5 | grupo `ladder` |
| [falling_platform/](plataforma/falling_platform/), [checkpoint/](plataforma/checkpoint/), [coin/](plataforma/coin/) | — | jogador na 2 | — |
| [spring/](plataforma/spring/), [spikes/](plataforma/spikes/) | — | jogador na 2 | quem toca: `bounce()` / `die()` |
| [enemy_walker/](plataforma/enemy_walker/) | — | 4 (máscara 1 + 3) | jogador com `bounce()` e `die()` |
| [projectile/](plataforma/projectile/) | — | procura 1 e 2 | quem é atingido: `die()` |
| [enemy_shooter/](plataforma/enemy_shooter/) | — | 4 (máscara 1 + 3) | `projectile/`; jogador com `bounce()` e `die()` |
| [boss/](plataforma/boss/) | — | 4 (máscara 1) | `projectile/`; jogador com `bounce()` e `die()` |

### point-and-click
Sem camadas (cliques usam polígonos). Sem autoload. O mouse é lido direto.

| Pasta | Input Map | Outras pastas |
|---|---|---|
| [walk/](point-and-click/walk/), [inventory/](point-and-click/inventory/), [ui/](point-and-click/ui/) | — | — |
| [hotspot/](point-and-click/hotspot/), [world_state/](point-and-click/world_state/) | — | `inventory/` |
| [room/](point-and-click/room/) | — | `hotspot/`, `walk/` |
| [cursor/](point-and-click/cursor/) | — | `hotspot/`, `inventory/` |
| [keypad/](point-and-click/keypad/) | — | `room/`, `hotspot/` |
| [adventure/](point-and-click/adventure/) | `back`, `journal`, `debug_areas` | todas acima |
| [hidden_object/](point-and-click/hidden_object/) | `hint`, `debug_areas`, `back` | `inventory/`, `cursor/` |

### puzzle
Sem camadas. Os puzzles não usam autoload; o menu e o shell usam `Sfx`, `Progress` e `Router`.

| Pasta | Input Map | Outras pastas |
|---|---|---|
| [common/](puzzle/common/) | `move_*`, `accept`, `undo`, `redo`, `restart`, `hint`, `back`, `debug_skip` | shell: autoloads `Sfx`, `Progress`, `Router` |
| [memory/](puzzle/memory/), [sequence/](puzzle/sequence/), [lights/](puzzle/lights/), [sokoban/](puzzle/sokoban/), [sliding/](puzzle/sliding/), [match3/](puzzle/match3/), [jigsaw/](puzzle/jigsaw/) | as de `common/` | `common/` |
| [pipes/](puzzle/pipes/) | + `rotate_back` | `common/` |
| [menu/](puzzle/menu/) | `back` | `autoloads/` |

### rpg
Camadas: 1 mundo, 2 jogador, 3 inimigos, 4 interação. Autoload `Sfx` só em `game/`.

| Pasta | Input Map | Camadas | Outras pastas |
|---|---|---|---|
| [stats/](rpg/stats/), [save/](rpg/save/) | — | — | — |
| [items/](rpg/items/) | — | `Pickup` na 4, procura a 2 | `stats/` |
| [inventory/](rpg/inventory/) | — | — | `items/`, `stats/` |
| [economy/](rpg/economy/) | — | — | `items/`, `inventory/` |
| [skills/](rpg/skills/) | `skill_1`–`skill_4` | — | `stats/` |
| [quests/](rpg/quests/) | — | — | `items/` |
| [world/](rpg/world/) | `interact` | 4 | — |
| [combat/](rpg/combat/) | — | 1, 2, 3 | `stats/`, `items/` |
| [ui/](rpg/ui/) | `inventory`, `skills`, `journal`, `cancel` | — | os sistemas que cada janela mostra |
| [game/](rpg/game/) | `move_*`, `attack`, `potion`, `quick_save`, `quick_load`, `debug_give`, `debug_time` | todas | tudo; autoload `Sfx` |

### rigging-2d
Sem física nem camadas. Nenhum componente usa autoload.

| Pasta | Input Map | Outras pastas |
|---|---|---|
| [rig/](rigging-2d/rig/) | só o `RigController`: `rig_next_joint`, `rig_prev_joint`, `rig_rotate_ccw`, `rig_rotate_cw`, `rig_toggle_skeleton` | — |
| [characters/humanoid/](rigging-2d/characters/humanoid/) | — | `rig/` |
| [demo/](rigging-2d/demo/) | as do `rig/` | `rig/`, `characters/humanoid/` |

### shoot-them-up
Sem camadas de física: os tiros medem a distância. Grupos `shmup_player` (nave) e `shmup_enemy` (inimigos, chefe e partes). Autoload `Sfx` (só a fase usa).

| Pasta | Input Map | Outras pastas |
|---|---|---|
| [playfield/](shoot-them-up/playfield/), [scroll/](shoot-them-up/scroll/), [fx/](shoot-them-up/fx/), [score/](shoot-them-up/score/) | — | — |
| [bullets/](shoot-them-up/bullets/) | — | alvos num grupo com `hit_radius`, `can_be_hit()`, `take_hit()` |
| [patterns/](shoot-them-up/patterns/), [weapons/](shoot-them-up/weapons/) | — | `bullets/` |
| [wingman/](shoot-them-up/wingman/), [items/](shoot-them-up/items/) | — | `weapons/` |
| [ship/](shoot-them-up/ship/) | `move_*`, `shoot`, `focus`, `bomb` | `weapons/`, `wingman/`, `items/`, `bullets/` |
| [enemies/](shoot-them-up/enemies/) | — | `patterns/`, `fx/`, `items/` |
| [stage/](shoot-them-up/stage/) | — | `enemies/`, `playfield/` |
| [boss/](shoot-them-up/boss/) | — | `patterns/`, `fx/` |
| [level/](shoot-them-up/level/) | `restart`, `debug_invincible`, `debug_boss`, `debug_hitboxes` | tudo; autoload `Sfx` |

### top-down
Camadas: 1 mundo, 2 jogador, 3 inimigo, 4 caixa, 5 ataque do jogador, 6 ataque do inimigo, 7 interagir, 8 aliado. Autoload `Sfx` (só a fase usa).

| Pasta | Input Map | Camadas | Outras pastas |
|---|---|---|---|
| [health/](top-down/health/), [hit_flash/](top-down/hit_flash/), [hit_stop/](top-down/hit_stop/), [fx/](top-down/fx/), [stamina/](top-down/stamina/), [torch/](top-down/torch/), [room/](top-down/room/), [room_camera/](top-down/room_camera/), [floor_button/](top-down/floor_button/), [crate/](top-down/crate/) | — | — | — |
| [hitbox/](top-down/hitbox/) | — | 5 e 6 | — |
| [interactable/](top-down/interactable/) | — | 7 | — |
| [pickup/](top-down/pickup/), [loot/](top-down/loot/) | — | — | quem pega: `collect()` |
| [door/](top-down/door/), [chest/](top-down/chest/), [sign/](top-down/sign/) | — | 1 | `interactable/` (+ `pickup/` no baú) |
| [breakable/](top-down/breakable/) | — | 1 | `hitbox/`, `loot/`, `pickup/`, `fx/` |
| [pit/](top-down/pit/) | — | procura 2 e 3 | quem cai: `fall_into_pit()` |
| [projectile/](top-down/projectile/) | — | 5 ou 6 | `hitbox/`, `fx/` |
| [status_effects/](top-down/status_effects/) | — | poça procura 2, 3 e 8 | `health/`; alvo com `apply_status()` |
| [skills/](top-down/skills/) | `skill_1`–`skill_3` | — | `stamina/` |
| [stealth/](top-down/stealth/) | `run`, `crouch`, `throw` | raios na 1 | jogador com `is_hidden()` e `is_crouching()`; tochas no grupo `lights` |
| [player/](top-down/player/) | `move_*`, `attack`, `dodge`, `interact`, `block`, `skill_1`–`skill_3`, `run`, `crouch`, `throw` | 2 (colide com 1 e 4) | `health/`, `hitbox/`, `interactable/`, `pickup/`, `stamina/`, `status_effects/`, `skills/`, `stealth/`, `fx/` |
| [enemy/](top-down/enemy/) | — | 3 (colide com 1 e 4) | `health/`, `hitbox/`, `hit_flash/`, `loot/`, `pickup/`, `fx/`, `projectile/`, `status_effects/`; `NavigationRegion2D` |
| [boss/](top-down/boss/) | — | 3 | `health/`, `hitbox/`, `hit_flash/`, `status_effects/`, `projectile/`, `fx/` |
| [ally/](top-down/ally/) | — | 8 | `health/`, `hitbox/`, `hit_flash/`, `status_effects/`, `fx/`; `NavigationRegion2D` |
| [dungeon/](top-down/dungeon/) | `new_dungeon` | todas | `level/`, `door/`, `chest/`, `enemy/`, `boss/`, `ally/`, `torch/`, `room/`, `tiles/` |
| [menu/](top-down/menu/) | `menu` | — | — |

### tower-defense
Sem camadas (alcance por distância). Autoload `Sfx` só em `game/`.

| Pasta | Input Map | Outras pastas |
|---|---|---|
| [map/](tower-defense/map/) | — | `TileMapLayer` com os dados `buildable` e `walkable` |
| [enemies/](tower-defense/enemies/), [fx/](tower-defense/fx/) | — | — |
| [towers/](tower-defense/towers/) | `cycle_target` | `enemies/` |
| [waves/](tower-defense/waves/) | `next_wave` | `enemies/` |
| [build/](tower-defense/build/) | `build_1`–`build_5`, `cancel`, `upgrade`, `sell` | `map/`, `towers/`, `enemies/` |
| [ui/](tower-defense/ui/) | — | `towers/`, `enemies/`, `waves/` |
| [game/](tower-defense/game/) | `pause`, `speed`, `debug_money`, `debug_skip` | tudo; autoload `Sfx` |

## 4. Mecânicas repetidas

| Mecânica | Onde aparece | Mais completa | Por quê |
|---|---|---|---|
| Vida | `acao/health/`, `top-down/health/`, `rpg/stats/`, `3d-basico/combat/` | [rpg/stats/](rpg/stats/) para RPG; [top-down/health/](top-down/health/) para ação | o `CharacterStats` tem atributos, defesa e desvio; os outros dois são iguais e simples |
| Hit flash | `acao/`, `top-down/` | iguais | mesmo shader |
| Hit stop | `acao/`, `top-down/` | [acao/hit_stop/](acao/hit_stop/) | tem `min_interval` para armas rápidas |
| Checkpoint | `base/`, `plataforma/` | [base/components/checkpoint/](base/components/checkpoint/) | ativa ao carregar um save sem tocar som |
| Inventário | `base/`, `rpg/`, `point-and-click/` | [rpg/inventory/](rpg/inventory/) | grade, pilhas, dividir, equipamento. Para aventura: [point-and-click/inventory/](point-and-click/inventory/) (combinar) |
| Itens no chão / moedas | `base/game/`, `plataforma/coin/`, `acao/pickups/`, `top-down/pickup/`, `rpg/items/` | [acao/pickups/](acao/pickups/) (ímã e power-ups); [rpg/items/](rpg/items/) (item com atributos) | |
| Efeitos de status | `top-down/status_effects/`, `rpg/stats/`, `tower-defense/enemies/` | [top-down/status_effects/](top-down/status_effects/) | Resource por efeito, ícones, poça, imunidade. O do `rpg/` muda atributos |
| Habilidades com recarga | `top-down/skills/`, `rpg/skills/` | [rpg/skills/](rpg/skills/) | árvore, pré-requisitos, passivas. O do `top-down/` tem ícone de recarga no HUD |
| Salvar | `base/`, `rpg/`, `clicker/`, `point-and-click/`, `puzzle/`, `cartas/`, `dialogo/`, `3d-basico/` | [rpg/save/](rpg/save/) | salva qualquer nó com `to_dict()`. Para jam: [base/autoloads/save/](base/autoloads/save/) |
| Câmera com tremor | `base/`, `acao/`, `top-down/`, `plataforma/`, `clicker/`, `cartas/`, `tower-defense/`, `3d-basico/` (3D) | [base/components/shake_camera/](base/components/shake_camera/) | trauma² com ruído + seguir com `look_ahead` |
| Texto flutuante / números de dano | `acao/fx/`, `cartas/fx/`, `clicker/feel/`, `tower-defense/fx/`, `top-down/fx/` | [acao/fx/](acao/fx/) | partículas, anéis e números num `_draw` só (aguenta muitos) |
| Tiros reaproveitados | `acao/bullets/`, `shoot-them-up/bullets/` | depende | [acao/bullets/](acao/bullets/) bate em paredes (raio de física); [shoot-them-up/bullets/](shoot-them-up/bullets/) aguenta milhares, com raspão, curva, aceleração e teleguiado |
| Sons gerados por código | `cartas/`, `clicker/`, `dialogo/`, `puzzle/`, `rpg/`, `tower-defense/`, `acao/`, `plataforma/`, `top-down/`, `3d-basico/`, `shoot-them-up/` | [tower-defense/sfx/](tower-defense/sfx/) | 12 vozes e intervalo mínimo entre o mesmo som. Com arquivos e volumes: [base/autoloads/audio/](base/autoloads/audio/) |
| Ondas de inimigos | `acao/waves/`, `tower-defense/waves/` | empate | `acao/`: aviso no chão e dificuldade crescente. `tower-defense/`: vários caminhos e chamar cedo |
| Inimigos em Resource | `acao/enemies/`, `tower-defense/enemies/` | depende do gênero | |
| Projétil | `top-down/projectile/`, `rpg/combat/`, `tower-defense/towers/`, `acao/bullets/` | [acao/bullets/](acao/bullets/) | centenas de tiros sem nós; atravessar |
| Interagir com aviso | `top-down/interactable/`, `rpg/world/`, `dialogo/npc/`, `3d-basico/interaction/` (raio da câmera) | [rpg/world/](rpg/world/) | `Interactor` escolhe o mais perto; serve para NPC, baú e porta |
| Diálogo | `dialogo/`, `rpg/` (conversa simples), `top-down/sign/` | [dialogo/](dialogo/) | escolhas, variáveis, eventos, voz, idioma |
| Menu, pausa, opções | `base/ui/`, menus de `cartas/`, `dialogo/`, `puzzle/`, `point-and-click/`, `top-down/` | [base/ui/](base/ui/) | menu completo, pausa, opções salvas, confirmação |
| Jogador de plataforma | `base/game/player/`, `plataforma/player/` | [plataforma/player/](plataforma/player/) | pulo duplo, parede, dash, escada, vazada |
| Baú e porta | `top-down/`, `rpg/world/`, `3d-basico/mechanisms/` (só porta, 3D) | [top-down/door/](top-down/door/) (botão e chave); [rpg/world/](rpg/world/) (porta para interior) | |
| Carteira | `rpg/economy/`, `tower-defense/build/` | iguais (simples) | |
| Virar carta | `cartas/card/`, `puzzle/memory/` | [cartas/card/](cartas/card/) | frente, verso, brilho, inclinação |

## 5. Faltando ou incompleto

Lista completa, com a tabela de classes repetidas: [OBSERVACOES.md](OBSERVACOES.md).

### Não encontrado em nenhum projeto
- **Trocar teclas no jogo** (remapear o Input Map pelas opções).
- **Controles de toque** para celular (nenhum projeto lê `InputEventScreenTouch`).
- **Multiplayer** local (tela dividida, dois controles) ou em rede.
- **Física com `RigidBody2D`:** objetos que rolam, corda, veículo. (Em 3D, caixas e bola com `RigidBody3D` estão no `3d-basico/`.)
- **Cutscene / sequência roteirizada** (câmera e personagens andando sozinhos).
- **Neblina / fog of war.**
- **Nadar e água** no `plataforma/`.

### Existe, mas só num projeto ou incompleto
- **Salvar:** não existe em `acao/`, `plataforma/`, `top-down/` (incluindo a masmorra) nem `tower-defense/`. (Para 3D: `3d-basico/save/`.) As estrelas das fases do `tower-defense/` não ficam salvas.
- **Menu de pausa** com botões: só `base/` e `3d-basico/`. Os outros pausam por conta própria (`tower-defense/` usa `time_scale`) ou não pausam.
- **Música e sons em arquivo com volumes separados:** só `base/`. Os outros usam sons gerados.
- **Exportar para a web:** só o `base/` tem o preset e as instruções.
- **Idioma:** só `dialogo/`; os outros projetos têm textos fixos em português.
- **Conquistas:** só `clicker/`.
- **Minimapa:** só na masmorra do `top-down/`; não existe na fase de teste nem no `rpg/`.
- **Diálogo no `top-down/` e no `rpg/`:** só placa e conversa simples. Para falas com escolhas, copie [dialogo/](dialogo/).
- **Copiar de dois projetos para o mesmo jogo:** vários `class_name` se repetem entre projetos, e o Godot não aceita dois iguais. Renomeie um deles antes. Os que mais colidem:
  - `Player`, `Enemy`, `Hud`, `Pickup`, `ItemData`, `Projectile`;
  - `Health`, `HitFlash`, `HitStop` (`acao` × `top-down`);
  - `StatusEffects`, `SkillBar`, `SkillData`, `Door`, `Chest`, `Interactable` (`rpg` × `top-down`);
  - `WaveSpawner`, `WaveData`, `EnemyData` (`acao` × `tower-defense`);
  - `Health`, `Hitbox`, `Hurtbox`, `Interactable`, `Torch` (`3d-basico` × `top-down`); `Interactor` (`3d-basico` × `rpg`);
  - `Inventory` (`base` × `rpg`), `Checkpoint` (`base` × `plataforma`), `CardData` (`cartas` × `puzzle`), `Room` (`point-and-click` × `top-down`).

## Licença

MIT: pode copiar, mudar e usar em jogos, inclusive comerciais. Veja [LICENSE](LICENSE).
