# top-down

Mecânicas de jogo 2D visto de cima, em Godot 4.7 com GDScript tipado. Abra o projeto e rode (F5). O menu tem:
- **Fase de teste:** 11 salas, uma para cada grupo de mecânicas, com o nome na tela e uma placa explicando o que testar.
- **Masmorra aleatória:** gerada por semente (F2 gera outra).

**Para entender o código:** cada pasta tem um `COMO_FUNCIONA.md` curto. Comece por `player/` e `hitbox/`.

| Sala | O que tem |
|---|---|
| 1. Andar, olhar e esquivar | 8 direções com aceleração, seta de direção, esquiva, passar atrás de colunas e árvores (ordenação por Y) |
| 2. Ataque e sensação | ataque corpo a corpo, hit stop, pisca branco, tremor, vasos e mato que quebram e soltam itens |
| 3. Interagir: placa e baú | aviso do botão perto, placa com texto, baú |
| 4. Caixa, botão, chave e porta | empurrar caixa, botão de chão que abre porta, chave e porta trancada |
| 5. Inimigos | patrulha, visão (distância + linha de visão), perseguição com NavigationAgent2D, desistir e voltar, atirador, itens ao morrer |
| 6. Buraco | cair volta ao início da sala; a esquiva passa por cima |
| 7. Iluminação | CanvasModulate, luz no jogador, tochas que tremem, sombras das paredes |
| 8. Combo, bloqueio e habilidades | combo de 3 golpes, bloqueio e parry, stamina, giro / investida / bola de fogo com recarga |
| 9. Status e inimigos novos | poças de veneno, queimadura, lentidão e gelo; inimigo que envenena; inimigo que foge |
| 10. Furtividade | cone de visão, suspeita (? e !), correr/agachar, moita, armário, pedra, escuro, ataque pelas costas |
| 11. Aliado e chefe | aliado que segue e luta; chefe com barra, fases e aviso antes dos golpes |

## Controles

| Ação | Teclado | Controle |
|---|---|---|
| Mover | WASD / setas | analógico esquerdo / direcional |
| Atacar | J ou Z | X (Xbox) |
| Esquivar | Espaço, K ou X | B |
| Interagir / fechar texto / armário | E, L ou C | A |
| Bloquear (no instante certo = parry) | Q ou I | RB |
| Habilidades: giro, investida, bola de fogo | R, F, G (ou U, O, P) | Y, RT, LT |
| Correr / agachar | Shift / Ctrl ou V | L3 / R3 |
| Jogar pedra | T ou H | LB |
| Nova masmorra (debug) | F2 | |
| Voltar ao menu | Esc | Start |
| Liga e desliga (só na fase de teste) | 1 ataque, 2 esquiva, 3 interagir, 4 seta de direção, 5 levar dano, 6 iluminação, 7 sombras, 8 hit stop, 9 pisca branco, 0 tremor | |

## Pastas

Cada pasta tem cena, script e imagens juntos. Para usar em outro jogo, copie a pasta e as pastas de que ela depende (coluna "Precisa de").

| Pasta | O que é | Precisa de |
|---|---|---|
| `health/` | `Health`: vida, `damage()`, `heal()`, sinais `changed` e `died` | nada |
| `hitbox/` | `Hitbox` (causa dano) e `Hurtbox` (recebe e emite `hurt`; tem `invincible`) | camadas de ataque (abaixo) |
| `hit_flash/` | `HitFlash`: shader que faz o `target` piscar branco | nada |
| `hit_stop/` | `HitStop`: `stop(tempo)` congela o jogo via `Engine.time_scale` | nada |
| `interactable/` | `Interactable`: área de interação com o aviso do botão; sinal `interacted(by)` | camada 7 |
| `pickup/` | `Pickup` (item no chão), `ItemData` (Resource: moeda, coração, chave), `ItemIcon` (desenho) e `items/*.tres` | quem pega precisa de `collect(item) -> bool` |
| `loot/` | `LootDrop`: `drop(posição, pai)` sorteia um item | `pickup/` |
| `sfx/` | sons gerados por código (autoload `Sfx`), sem arquivos | autoload `Sfx` |
| `fx/` | `Puff`: pedacinhos que se espalham; `FloatText`: texto que sobe e some | nada |
| `player/` | jogador com máquina de estados (parado, andando, atacando com combo, bloqueando, esquivando, habilidade, escondido, levando dano, caindo) | `health/`, `hitbox/`, `interactable/`, `pickup/`, `stamina/`, `status_effects/`, `skills/`, `stealth/`, `fx/`, ações do Input Map |
| `stamina/` | `Stamina`: `spend()`, `drain()`, recupera parado | nada |
| `status_effects/` | `StatusEffects` (veneno, queimadura, lentidão, congelado), `StatusEffectData` + `effects/*.tres`, `StatusZone` (poça) | `health/`; quem recebe precisa de `apply_status()` |
| `skills/` | `SkillSet` (recarga + stamina), `SkillData` + `data/*.tres`, `SkillBar` (ícones no HUD) | `stamina/` |
| `stealth/` | `Awareness` (cone e suspeita), `NoiseEvent`, `HidingSpot` (moita e armário), `ThrownStone` | jogador com `is_hidden()`/`is_crouching()`; tochas no grupo `lights` |
| `boss/` | chefe com 3 fases e aviso antes dos golpes | `health/`, `hitbox/`, `hit_flash/`, `status_effects/`, `projectile/`, `fx/` |
| `ally/` | aliado que segue, luta e acha o caminho sozinho (desvia se travar) | `health/`, `hitbox/`, `hit_flash/`, `status_effects/`, `fx/`, camada 8, `NavigationRegion2D` |
| `dungeon/` | `DungeonGenerator` (só dados) e `dungeon.tscn` (monta, tranca portas, minimapa, F2) | quase tudo; estende `level/level.gd` |
| `menu/` | menu inicial | nada |
| `enemy/` | `Enemy` (`enemy.tscn`), atirador (`shooter.tscn`), guarda furtivo (`guard.tscn`), covarde (`coward.tscn`) e venenoso (`poison.tscn`), mesmo script | `health/`, `hitbox/`, `hit_flash/`, `loot/`, `pickup/`, `fx/`, `projectile/`, um `NavigationRegion2D` na fase, jogador no grupo `player` |
| `projectile/` | tiro reto (`projectile.tscn`) e bola de fogo do jogador (`fireball.tscn`) | `hitbox/`, `fx/` |
| `crate/` | caixa que anda 1 tile por `push(dir)` | o jogador chama `push` (já faz) |
| `door/` | porta: `set_open(bool)`; com `needs_key` abre com `use_key()` | `interactable/` |
| `chest/` | baú que entrega um `ItemData` | `interactable/`, `pickup/` |
| `sign/` | placa: emite `read(text)`; ligue no que mostra o texto | `interactable/` |
| `floor_button/` | botão de chão: emite `pressed_changed(bool)`; ligue em `set_open` da porta | nada |
| `breakable/` | vaso (`pot.tscn`) e mato (`bush.tscn`) | `hitbox/`, `loot/`, `pickup/`, `fx/` |
| `pit/` | buraco: chama `fall_into_pit()` em quem está em cima (jogador volta ao início da sala, inimigo cai e some); o `NavigationObstacle2D` tira o buraco da navegação | quem cai precisa desse método (jogador e inimigo têm) |
| `torch/` | tocha com `PointLight2D` que treme | nada |
| `room/` | `Room`: retângulo da sala, nome e `dark` | nada |
| `room_camera/` | `RoomCamera`: segue o alvo presa na sala, desliza na troca, `shake()` | nada |
| `tiles/` | `tiles.png` e `tileset.tres` (física na camada 1, oclusão para sombra) | nada |
| `level/` | fase de teste, HUD e troca de sala | tudo acima |

Um autoload só: `Sfx` (som). Só a fase chama; os objetos se falam por sinais e por métodos com nome (`collect`, `use_key`, `push`, `fall_into_pit`, `apply_status`, `stun`, `hear_noise`).

## Input Map

`move_left`, `move_right`, `move_up`, `move_down`, `attack`, `dodge`, `interact`, `block`, `skill_1`, `skill_2`, `skill_3`, `run`, `crouch`, `throw`, `new_dungeon`, `menu`. Para recriar: `godot --headless --path . -s res://tools/setup_input.gd`.

## Camadas de colisão

| Camada | Nome | Quem está nela | Quem procura nela (máscara) |
|---|---|---|---|
| 1 | mundo | paredes, portas, baú, placa, vasos | jogador, inimigo, caixa, tiro, visão do inimigo, navegação |
| 2 | jogador | jogador | pickup, buraco, botão de chão, moita, poça de status |
| 3 | inimigo | inimigos e chefe | caixa, buraco, poça de status |
| 4 | caixa | caixas | jogador, inimigo, botão de chão |
| 5 | ataque_jogador | espada, giro, investida, bola de fogo, espada do aliado | `Hurtbox` de inimigos, chefe, vasos e tiros |
| 6 | ataque_inimigo | corpo do inimigo, tiro, golpes do chefe | `Hurtbox` do jogador e do aliado |
| 7 | interagir | `Interactable` | `InteractArea` do jogador |
| 8 | aliado | aliado | poça de status |

## Como funciona

Resumo por mecânica. Detalhes no `COMO_FUNCIONA.md` de cada pasta.

### Jogador (`player/`)
- **Nós:**
  - `Player` (`CharacterBody2D`), com `Sword`, `SpinHit` e `DashHit` (`Hitbox`), `Hurtbox` e `InteractArea`;
  - componentes `Health`, `Stamina`, `StatusEffects` e `SkillSet`.
- **Sinais:** `state_changed`, `health_changed`, `inventory_changed`, `hit_landed`, `hurt`, `died`, `combo_hit(golpe)`, `blocked`, `parried(atacante)`, `action_failed(motivo)`.
- **Ordem a cada frame:**
  1. Congelado → não faz nada.
  2. O estado decide: andar, atacar/combo, esquivar, bloquear, habilidade ou jogar pedra.
  3. `move_and_slide()`.
  4. Stamina recupera (mais rápido parado).
  5. Correndo → `NoiseEvent`.
  6. Empurra caixa, procura algo para interagir e atualiza o visual.
- **Movimento:** `Input.get_vector` já limita o tamanho a 1 (a diagonal não fica mais rápida); `facing` é arredondado para 8 direções.
- **Combo:** apertar durante o golpe ou até `combo_window` depois → próximo golpe (`combo_hit`). O 3º é mais forte.
- **Bloqueio:**
  - golpe vindo da frente → menos dano e gasta stamina → `blocked`;
  - até `parry_window` depois de apertar → parry: `stun()` em quem atacou ou `destroy()` no tiro → `parried`.

### Dano (`hitbox/`, `health/`)
1. A `Hurtbox` olha a cada frame as `Hitbox` encostadas.
2. `can_hit()` → `hit_landed` na Hitbox e `hurt(hitbox)` na Hurtbox.
3. O dono tira vida em `Health` → `changed`; zerou → `died`.
4. `Hitbox.effect` aplica status; `Hitbox.attacker` diz quem bateu (para o parry e o ataque pelas costas).

### Stamina, status e habilidades (`stamina/`, `status_effects/`, `skills/`)
- **Stamina:**
  - `spend()` falha sem stamina; `drain()` devolve o que faltou.
  - Sinais `changed`, `exhausted`.
- **StatusEffects:**
  - `apply(efeito)` → `applied`;
  - tique de dano direto na `Health` → `ticked`;
  - acabou → `expired`;
  - o dono lê `speed_mult()` e `is_frozen()`.
- **StatusZone:** chama `apply_status()` em quem pisa.
- **SkillSet:**
  1. `try_use(i)` confere a recarga e a stamina.
  2. Deu certo → `used`; não deu → `failed("recarga" | "stamina")`.
  3. O jogador faz o giro, a investida ou a bola de fogo.

### Inimigos (`enemy/`)
- **Nó:** `Enemy` (`CharacterBody2D`), com `NavigationAgent2D`, `Hitbox` de toque, `Hurtbox`, `Health`, `HitFlash`, `LootDrop` e, opcionais, `StatusEffects` e `Awareness`.
- **Sinais:** `died`, `backstabbed`.
- **Estados:** patrulha → persegue → volta, mais mira (atirador), dano, investiga, foge e atordoado.
- **Visão:**
  - sem `Awareness`: distância + raio sem parede;
  - com `Awareness`: cone + suspeita.
- **Território:** fora do `territory` (a sala) não vê e volta.

### Furtividade (`stealth/`)
- **Awareness** (filho do inimigo): sinal `state_changed`.
  1. Vê o jogador → a suspeita enche.
  2. Passou de `suspicious_at` → desconfiado: vai investigar o `interest`.
  3. Cheia → alerta: persegue.
  4. Sem ver → esvazia.
- **O que muda a visão:**
  - no escuro, a fase põe `darkness = 1`;
  - agachar reduz o alcance;
  - `is_hidden()` (moita ou armário) não é visto.
- **NoiseEvent.make():** chama `hear_noise()` no grupo `noise_listeners`. A pedra (`ThrownStone`) faz barulho onde cai.
- **Ataque pelas costas:** inimigo com `Awareness`, não alerta, golpe vindo de trás → morre → `backstabbed`.

### Chefe e aliado (`boss/`, `ally/`)
- **Boss:**
  - Sinais: `activated`, `phase_changed`, `health_changed`, `slammed`, `died`.
  - Ordem: dorme → anda → avisa (`TELEGRAPH`, desenha a área) → ataca → recupera.
  - A vida passa de `phase_at` → nova fase.
- **Ally:**
  - Sinais: `recruited`, `knocked_out`.
  - Ordem: espera → segue (`NavigationAgent2D`) → luta com o inimigo mais perto que dá para ver.
  - Travou → desliza pela parede e refaz o caminho.
  - Inimigo sem caminho → desiste dele por `give_up_time`.
  - Jogador sem caminho → espera no ponto mais perto.
  - Troca de sala: perto do jogador entra junto; longe, vem andando.

### Objetos (`door/`, `chest/`, `crate/`, `floor_button/`, `sign/`, `breakable/`, `pit/`, `interactable/`)
- **Interactable:** `Area2D` na camada 7 → `interacted(por)`. O jogador escolhe o mais perto da frente.
- **Sinais:**
  - Porta: `opened`. Baú: `opened`. Caixa: `moved`.
  - Botão de chão: `pressed_changed(bool)`, que se liga em `door.set_open`.
  - Placa: `read(texto)`, que se liga em `hud.show_dialog`.
  - Vaso e mato: `broken`.
- **Buraco:** chama `fall_into_pit()` em quem está em cima.

### Fase (`level/`) e masmorra (`dungeon/`)
- **Sinal:** `room_entered(sala)`.
- **Troca de sala:**
  1. O jogador sai do retângulo da sala.
  2. Pausa → a câmera desliza → o jogador anda `enter_push` px para dentro.
  3. Despausa → traz o aliado → `room_entered`.
- **A fase liga:**
  - `hit_landed` → `HitStop` + tremor;
  - `hurt` → parada maior;
  - `died` → `respawn()`;
  - chefe `activated` → barra no HUD;
  - `parried` e `combo_hit` → texto flutuante.
- **Sala escura:** o `CanvasModulate` escurece e a luz do jogador acende. Os guardas recebem `darkness`.
- **Masmorra:**
  - Sinais: `generated(semente)`, `room_cleared(célula)`.
  - O `DungeonGenerator` faz a árvore de salas (só dados).
  - `dungeon.gd` monta tiles, portas e inimigos.
  - `room_entered` com inimigos vivos → fecha as portas. O último `died` → abre.
- **Navegação:** `Walls`, `Decor` e os buracos estão no grupo `nav_source`; o `NavigationPolygon` é assado a partir deles.
- **Ordenação por Y:** `World` tem `y_sort_enabled`; coluna e árvore são tiles 16x32 com a origem na base.

## Som

- `Sfx.play("id")`: sons gerados ao abrir o jogo (lista `SOUNDS` em `sfx/sfx.gd`).
- A fase liga os sinais aos sons em `_connect_sounds()`: espada, acerto, dano, esquiva, bloqueio, parry, moeda, chave, baú, porta, inimigos, alerta, aliado, chefe.
- Para usar em outro projeto: copie `sfx/` e registre o autoload `Sfx`.

## Tela

640x360, esticada com `canvas_items` (abre maximizada; F11 = tela cheia). Textos com fonte 8 ficam nítidos porque são desenhados na resolução da janela.

## Ferramentas (`tools/`)

Tudo visual é gerado por código, então dá para mudar e gerar de novo:

```
godot --headless --path . -s res://tools/gen_tiles.gd      # tiles.png
godot --headless --import --path .
godot --headless --path . -s res://tools/build_tileset.gd  # tileset.tres
godot --headless --path . -s res://tools/build_data.gd    # .tres de efeitos e habilidades
godot --headless --path . -s res://tools/build_scenes.gd   # cenas dos objetos
godot --headless --path . -s res://tools/build_level.gd    # fase de teste e navegação
godot --headless --path . -s res://tools/build_dungeon.gd  # cena da masmorra e menu
godot --headless --path . -s res://tools/smoke_test.gd     # testa as mecânicas antigas
godot --headless --path . -s res://tools/smoke_test_new.gd # testa as mecânicas novas
```

Atenção: os `build_*.gd` sobrescrevem as cenas. Se editar uma cena no editor, não rode o gerador dela de novo.

## Janela e tela cheia

- Abre maximizada (Display > Window > Size > Mode = Maximized).
- **F11** liga e desliga a tela cheia: autoload `ScreenMode` (`screen_mode/`), ação `toggle_fullscreen`. Se a ação faltar, ele mesmo cria.
- O jogo é desenhado na resolução da janela (`canvas_items`), então fica nítido acima de HD (1080p, 1440p, 4K). O tamanho do `viewport` é só a base das posições e do HUD.
- A janela maximizada raramente é 16:9: aparecem faixas pretas dos lados ou em cima (`aspect = keep`). Em tela cheia num monitor 16:9, não.

## Limitações

- Som só com bipes gerados por código; sem música.
- Sem salvar (nem a masmorra).
- Sem menu de pausa.
- Diálogo só com placas (para escolhas, use `dialogo/`).
- Classes com nome igual a outros projetos: `Player`, `Enemy`, `Hud`, `Pickup`, `Projectile`, `ItemData`, `ItemIcon`, `Health`, `HitFlash`, `HitStop`, `StatusEffects`, `StatusEffectData`, `SkillBar`, `SkillData`, `Door`, `Chest`, `Interactable`, `Room`.
- Lista de toda a biblioteca: [../OBSERVACOES.md](../OBSERVACOES.md).
