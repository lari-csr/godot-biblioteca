# acao

Tiro em arena 2D visto de cima, em Godot 4.7 com GDScript tipado. Abra o projeto e rode (F5): a arena de teste começa as ondas sozinha. F1 abre o painel de debug para pular para qualquer onda.

**Para entender o código:** cada pasta tem um `COMO_FUNCIONA.md` curto. Comece por `player/` e `bullets/`.

## O que tem

- **Jogador:** 8 direções com aceleração, mira com o mouse ou com o analógico direito, tiro segurando o botão, dash invencível, vida com invencibilidade piscando e knockback, câmera que se adianta na direção da mira, cursor de mira próprio (com o arco da recarga).
- **Armas** (em Resource): pistola, espingarda, metralhadora e perfurante (atravessa inimigos). Troca por 1-4, roda do mouse, Q/E ou LB/RB. Munição e recarga, que dá para desligar (`ammo_enabled` no `Gun`).
- **Projéteis reaproveitados:** os tiros são dados num array, sem nó. Um raio por tiro e um `_draw` para todos. O teste solta 1500 tiros sem criar nenhum nó.
- **Inimigos** (em Resource): corredor, atirador que mantém distância, tanque lento com muita vida, kamikaze que explode perto. Não se empilham e levam knockback.
- **Ondas** (em Resource): quais inimigos, quantos e o intervalo. Aviso no chão antes de surgir, contagem regressiva, dificuldade crescente (vida, velocidade e quantidade) e contador na tela. Depois da última onda, ela se repete, cada vez mais difícil.
- **Progressão:** moedas puxadas quando o jogador chega perto, power-ups temporários (velocidade, tiro triplo) e cura, e escolha de 1 de 3 melhorias entre ondas (dano, velocidade, vida).
- **Sensação:** hit stop, tremor de câmera, inimigo piscando branco, partículas no impacto e na morte, números de dano subindo.

## Controles

| Ação | Teclado e mouse | Controle |
|---|---|---|
| Mover | WASD / setas | analógico esquerdo / direcional |
| Mirar | mouse | analógico direito |
| Atirar (segurar) | botão esquerdo ou J | RT |
| Dash | Espaço, Shift ou botão direito | A ou LT |
| Recarregar | R | X |
| Trocar arma | 1-4, roda do mouse, Q/E | LB/RB |
| Escolher melhoria | 1-3 ou clique | direcional + A |
| Debug: pular onda | F1, depois ←/→ e Enter | Back/Select |
| Recomeçar (fim de jogo) | Enter | A |

## Pastas

Cada pasta tem script, cena e dados juntos. Para usar em outro jogo, copie a pasta e as de que ela depende.

| Pasta | O que é | Precisa de |
|---|---|---|
| `health/` | `Health`: vida, `damage()`, `heal()`, sinais `changed` e `died` | nada |
| `hit_flash/` | `HitFlash`: shader que faz o `target` piscar branco | nada |
| `hit_stop/` | `HitStop`: `stop(tempo)` via `Engine.time_scale`, com intervalo mínimo para armas rápidas | nada |
| `bullets/` | `BulletPool`: tiros reaproveitados; sinal `impact` | quem leva tiro tem `take_hit(damage, impulse, point)` |
| `weapons/` | `WeaponData` (Resource) e `Gun` (intervalo, espalhamento, munição, recarga, tiro triplo); `.tres` das armas | `bullets/` |
| `enemies/` | `EnemyData` (Resource), `Enemy` (`enemy.tscn`, um script para os 4 tipos) e os `.tres` | `health/`, `hit_flash/`, `weapons/`, `bullets/` |
| `waves/` | `WaveGroup`, `WaveData`, `WaveSet` (Resources) e `WaveSpawner` (contagem, aviso, surgimento) | `enemies/` |
| `pickups/` | `PickupData` (Resource) e `Pickup` (moeda puxada, power-ups); `.tres` dos itens | quem pega tem `collect(data)` e `magnet_radius` |
| `upgrades/` | `UpgradeData` (Resource) e `UpgradeMenu` (escolha 1 de 3); `.tres` das melhorias | nada |
| `fx/` | `Effects`: partículas, anéis e números de dano num `_draw` só | nada |
| `camera/` | `AimCamera`: segue o alvo e se adianta para `aim_point`; `shake()` | alvo com `aim_point` |
| `crosshair/` | `Crosshair`: cursor próprio (esconde o do sistema) | alvo com `aim_point` (ou segue o mouse) |
| `arena/` | `Arena`: chão, paredes e pilares com colisão, a partir dos valores exportados | nada |
| `player/` | jogador | `health/`, `weapons/`, `bullets/`, `pickups/`, `upgrades/`, ações do Input Map |
| `sfx/` | autoload `Sfx`: sons gerados por código (`play(id)`) | autoload `Sfx` |
| `level/` | arena de teste, HUD e ligação de tudo | tudo acima |

Autoload só para o som (`Sfx`). Os objetos avisam por sinais (`damaged`, `died`, `exploded`, `wave_cleared`...) e a fase (`level/level.gd`) liga os efeitos e os sons; nenhum componente chama o `Sfx`.

### Criar sem mexer no código

- **Arma nova:** duplique um `.tres` de `weapons/`, mude os valores e coloque na lista `weapons` do `Gun` do jogador (`player/player.tscn`, nó `Barrel/Gun`).
- **Inimigo novo:** duplique um `.tres` de `enemies/` (comportamento, vida, cor, lados do polígono, arma...).
- **Ondas:** edite `waves/waves.tres` (grupos com inimigo, quantidade, intervalo e atraso; crescimento da dificuldade).
- **Melhoria ou power-up:** duplique um `.tres` de `upgrades/` ou `pickups/`.

## Como funciona

Resumo por mecânica. Detalhes no `COMO_FUNCIONA.md` de cada pasta.

### Jogador (`player/`)
- **Nós:** `CharacterBody2D` com `player.gd`, `Barrel/Gun` e `Health`.
- **Sinais:** `hurt`, `died`, `health_changed`, `coins_changed`, `powerups_changed`.
- **Ordem a cada frame:**
  1. Lê o movimento e acelera com `move_toward`.
  2. Calcula `aim_point`: o analógico direito tem prioridade, senão o mouse.
  3. Segurando `shoot` → chama `gun.try_fire(direção)`.
  4. `dash` → corre por `dash_time`, invencível.
- **Dano:** `take_hit()` tira vida, empurra, pisca invencível e emite `hurt` (e `died` no fim).

### Armas (`weapons/`)
- **Nós:** `Gun` (`Node2D` na ponta do cano). Dados em `WeaponData` (`.tres`).
- **Sinais:** `fired`, `weapon_changed`, `ammo_changed`, `reload_started`, `reload_finished`.
- **Ordem em `try_fire()`:**
  1. Confere o intervalo e a recarga.
  2. Sem munição → recarrega.
  3. Calcula as direções (espalhamento, tiro triplo).
  4. Para cada direção, chama `BulletPool.fire()`.
  5. Gasta munição e emite `fired`.

### Tiros (`bullets/`)
- **Nós:** um `BulletPool` (`Node2D`). Cada tiro é só um dado numa lista, sem nó.
- **Sinal:** `impact(ponto, normal, cor, alvo)`.
- **Ordem a cada frame, para cada tiro:**
  1. Lança um raio até a próxima posição.
  2. Bateu em quem tem `take_hit` → dano.
  3. Bateu → emite `impact` e some (com `pierce`, atravessa).
  4. Um `_draw()` desenha todos.

### Inimigos (`enemies/`)
- **Nós:** `CharacterBody2D` com `enemy.gd`, `Health`, `HitFlash`, `Gun` (atirador). Dados em `EnemyData`.
- **Sinais:** `damaged(inimigo, dano, ponto)`, `died(inimigo)`, `exploded(inimigo, raio)`.
- **Ordem a cada frame:**
  1. O comportamento decide a velocidade: perseguir, manter distância ou kamikaze.
  2. Soma a separação dos vizinhos.
  3. Encostou → `take_hit()` no jogador.
- **Levou tiro:** empurrão → pisca → `damaged` → perde vida → `died`.

### Ondas (`waves/`)
- **Nós:** `WaveSpawner`. Dados: `WaveSet` → `WaveData` → `WaveGroup`.
- **Sinais:** `countdown_changed`, `wave_started`, `enemy_spawned`, `wave_cleared`.
- **Ordem:**
  1. `start_countdown()` (3, 2, 1) → `wave_started`.
  2. Fila com o horário de cada inimigo.
  3. Aviso no chão → `enemy_spawned`.
  4. Todos mortos → `wave_cleared`.

### Itens e melhorias (`pickups/`, `upgrades/`)
- **Pickup:**
  - `Node2D` sem física; mede a distância até o jogador.
  - Perto de `magnet_radius` → voa até ele e chama `collect(data)`.
- **UpgradeMenu:**
  1. `open()` sorteia 3, pausa e mostra o mouse.
  2. Escolheu → emite `chosen(melhoria)`.
  3. A fase chama `player.apply_upgrade()`.

### Sensação (`hit_stop/`, `hit_flash/`, `fx/`, `camera/`, `crosshair/`)
- **`HitStop.stop(t)`:** baixa o `Engine.time_scale`. Tem `min_interval` para armas rápidas.
- **`HitFlash.flash()`:** shader branco no `target`.
- **`Effects`:** partículas, anéis e números, num `_draw` só.
- **`AimCamera`:** se adianta para o `aim_point`. `shake()` usa tempo real, então não congela no hit stop.
- **`Crosshair`:** cursor próprio, com o arco da recarga.

### A fase liga tudo (`level/level.gd`)
- `enemy_spawned` → liga `damaged`, `died` e `exploded` do inimigo.
- `damaged` → número + faíscas + hit stop.
- `died` → partículas + tremor + moedas.
- `wave_cleared` → "onda completa" → `UpgradeMenu.open()` → `chosen` → próxima contagem.
- `player.died` → tela de fim; Enter recomeça.

## Input Map

`move_left`, `move_right`, `move_up`, `move_down`, `aim_left`, `aim_right`, `aim_up`, `aim_down`, `shoot`, `dash`, `reload`, `next_weapon`, `prev_weapon`, `weapon_1` a `weapon_4`, `debug_waves`. Para recriar: `godot --headless --path . -s res://tools/setup_input.gd`.

## Camadas de colisão

| Camada | Nome | Quem está nela | Quem procura nela |
|---|---|---|---|
| 1 | mundo | paredes e pilares | jogador, inimigos, todos os tiros, visão do atirador, ponto de surgimento |
| 2 | jogador | jogador | tiros dos inimigos |
| 3 | inimigo | inimigos | outros inimigos (não se empilham), tiros do jogador |

A máscara dos tiros vem do `hit_mask` do `Gun`: jogador = 1 + 3, atirador = 1 + 2.

## Tela

640x360, esticada com `canvas_items` (abre maximizada; F11 = tela cheia).

## Ferramentas (`tools/`)

```
godot --headless --path . -s res://tools/setup_input.gd     # ações do Input Map
godot --headless --path . -s res://tools/make_resources.gd  # .tres de armas, inimigos, itens, melhorias e ondas
godot --headless --path . -s res://tools/build_scenes.gd    # cenas do jogador, inimigo, item e arena
godot --headless --path . -s res://tools/smoke_test.gd      # testa as mecânicas
```

Atenção: `make_resources.gd` e `build_scenes.gd` sobrescrevem os arquivos. Depois de editar algo no editor, não rode o gerador correspondente.

## Som (`sfx/`)

- Cada arma tem `sound` e `sound_pitch` no `.tres`.
- A fase toca o som nos mesmos sinais que já usava para tremor e partículas.
- Os sons são montados em código (ondas quadrada, triângulo, seno e ruído). Detalhes em `sfx/COMO_FUNCIONA.md`.

## Janela e tela cheia

- Abre maximizada (Display > Window > Size > Mode = Maximized).
- **F11** liga e desliga a tela cheia: autoload `ScreenMode` (`screen_mode/`), ação `toggle_fullscreen`. Se a ação faltar, ele mesmo cria.
- O jogo é desenhado na resolução da janela (`canvas_items`), então fica nítido acima de HD (1080p, 1440p, 4K). O tamanho do `viewport` é só a base das posições e do HUD.
- A janela maximizada raramente é 16:9: aparecem faixas pretas dos lados ou em cima (`aspect = keep`). Em tela cheia num monitor 16:9, não.

## Limitações

- Som só com bipes gerados por código; sem música.
- Sem salvar (recorde, progresso).
- Sem menu de pausa (o menu de melhorias pausa, mas não há tela de pausa).
- Classes com nome igual a outros projetos: `Player`, `Enemy`, `EnemyData`, `Hud`, `Pickup`, `Health`, `HitFlash`, `HitStop`, `WaveSpawner`, `WaveData`, `WaveGroup`, `UpgradeData`.
- Lista de toda a biblioteca: [../OBSERVACOES.md](../OBSERVACOES.md).
