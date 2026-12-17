# tower-defense

Tower defense 2D visto de cima (Godot 4.7, GDScript tipado). Rode com F5 e escolha a fase.

**Para entender o código:** cada pasta tem um `COMO_FUNCIONA.md` curto. Comece por `map/`.

## O que tem

- **Mapa:**
  - `TileMapLayer` diz onde pode construir e onde o inimigo anda;
  - caminho com `Path2D` (pode ter mais de um);
  - modo labirinto (`maze_mode`): rota com `AStarGrid2D`, sem deixar fechar a passagem;
  - base com vidas.
- **Torres** (Resource):
  - rápida, canhão (área), gelo (lentidão), laser (contínuo, queima), suporte (fortalece vizinhas);
  - prévia na grade com alcance, verde ou vermelha;
  - alvo: primeiro, último, mais forte, mais perto;
  - 3 níveis, venda por 70%, painel com números;
  - a cabeça gira para mirar.
- **Inimigos** (Resource):
  - comum, rápido, blindado (resiste a físico), voador, divisor (vira 3 filhotes), chefe;
  - barra de vida, lentidão e queimadura, dinheiro ao derrotar.
- **Ondas** (Resource):
  - tipos, quantidade, intervalo, espera e caminho;
  - prévia da próxima onda;
  - chamar mais cedo dá bônus;
  - velocidade 1x/2x/3x e pausa que deixa construir;
  - vitória e derrota com estrelas.
- **Sensação:** projéteis com rastro, explosões, números de dano, tremor quando a base leva dano, sons.

## Controles

| Ação | Tecla |
|---|---|
| Construir torre 1 a 5 | 1–5 ou o menu à direita |
| Construir / selecionar | clique |
| Construir várias | Shift + clique |
| Cancelar | botão direito ou Esc |
| Melhorar / vender | U / X |
| Trocar o alvo | T |
| Próxima onda | N |
| Pausa / velocidade | Espaço / F |
| **Debug:** +$500 / pular onda | F1 / F2 |

## A demo

| Fase | O que mostra |
|---|---|
| 1 — Vale das Duas Trilhas | 2 caminhos que se juntam. Ondas usam um ou outro. |
| 2 — Campo Aberto | Labirinto: torres viram paredes. A rota aparece tracejada e muda na prévia. |

- Cada fase tem 8 ondas. A 8ª tem o chefe.
- A fase 2 tem mais vida por inimigo (×1,15).

## Fórmulas (para ajustar)

- **Nível da torre** (`data/towers/*.tres`):
  - dano × `damage_per_level` (1,45) por nível;
  - alcance + `range_per_level` (12);
  - tiros × `rate_per_level` (1,1).
- **Venda:** `sell_ratio` (70%) × tudo que foi gasto na torre.
- **Suporte:** +25% dano e +15% velocidade. +10% de dano por nível. Não soma: vale o melhor.
- **Resistência:** dano × (1 − `resist`). O blindado leva 25% do físico.
- **Lentidão:** velocidade × (1 − lentidão × (1 − `slow_resist`)).
- **Vida na onda:** `max_hp` × `hp_mult` da onda.
- **Chamar cedo:** segundos que faltam × 2 (`early_bonus_per_second`).
- **Estrelas:** ≥ 80% das vidas = 3, ≥ 40% = 2, senão 1.

## Pastas

| Pasta | O que é | Precisa de |
|---|---|---|
| `map/` | `BuildGrid`, `MazeRouter`, `Base`, tiles | `TileMapLayer` com dados `buildable` e `walkable` |
| `enemies/` | `EnemyData`, `Enemy` | nada |
| `towers/` | `TowerData`, `Tower`, `Projectile` | `enemies/` |
| `waves/` | `WaveData`, `WaveGroup`, `WaveSpawner` | `enemies/` |
| `build/` | `Builder`, `Wallet` | `map/`, `towers/`, `enemies/` |
| `fx/` | tremor, explosão, números | nada |
| `ui/` | barra, menu, prévia, painel, fim | `towers/`, `enemies/`, `waves/` |
| `game/` | menu, fases, cena principal | tudo; autoload `Sfx` |
| `sfx/` | sons gerados por código | autoload `Sfx` |
| `data/` | todos os `.tres` | — |

- **Input Map:**
  - construir: `build_1` a `build_5`, `cancel`;
  - torre: `upgrade`, `sell`, `cycle_target`;
  - partida: `next_wave`, `pause`, `speed`;
  - debug: `debug_money`, `debug_skip`.
- **Camadas de colisão:** nenhuma. Alcance e acertos usam distância.
- **Autoload:** só `Sfx`. Os sistemas não usam; só `game/main.gd`.

## Como funciona

Resumo por mecânica. Detalhes no `COMO_FUNCIONA.md` de cada pasta.

### Mapa e base (`map/`)
- **Nós:**
  - `Ground` (`TileMapLayer`), em que cada tile tem os dados `buildable` e `walkable`.
  - `BuildGrid` (`Node`).
  - `MazeRouter` (`Node`, `AStarGrid2D`).
  - `Base` (`Node2D`).
- **Sinais:** `BuildGrid.changed`, `MazeRouter.routes_changed`, `Base.damaged` / `destroyed`.
- **Ordem no labirinto:**
  1. `occupy(célula)` → `changed`.
  2. O `MazeRouter` marca a célula como sólida → recalcula → `routes_changed`.
  3. A cena troca a rota dos inimigos.
- **`would_block()`:** testa antes de construir se a passagem fecharia.

### Construção e dinheiro (`build/`)
- **Nós:** `Builder` (`Node2D`, prévia na grade) e `Wallet` (`Node`).
- **Sinais:**
  - `Builder`: `placed`, `upgraded`, `sold`, `selection_changed`, `placing_changed`, `failed(motivo)`.
  - `Wallet`: `changed`.
- **Ordem:**
  1. `start_placing(torre)` → a prévia segue o mouse.
  2. `reason()` diz se pode construir ("" = pode).
  3. Clique → `try_place()` → paga → cria a `Tower` → `occupy()` → `placed`.

### Torres (`towers/`)
- **Nós:** `Tower` (`Node2D`) e `Projectile` (`Node2D`). Dados em `TowerData`.
- **Sinais:** `Tower.fired`, `Tower.projectile_spawned`, `Projectile.impact`.
- **Ordem a cada frame:**
  1. Procura no grupo `enemies` quem está no alcance e escolhe pelo modo de alvo.
  2. Gira até mirar.
  3. Atira:
     - laser: dano direto;
     - as outras: cria um `Projectile` → `projectile_spawned`.
  4. O projétil persegue → dano, área, lentidão ou queimadura → `impact`.
- **Suporte:** `refresh_support()` dá o bônus do melhor suporte no alcance.

### Inimigos (`enemies/`)
- **Nó:** `Enemy` (`Node2D`, sem física). Dados em `EnemyData`.
- **Sinais:** `damaged` (somado a cada 0,2 s), `died`, `reached_end`.
- **Ordem:**
  1. `setup(dados, mult_vida)` → `set_route(pontos)`.
  2. Anda de ponto em ponto.
  3. `take_damage(valor, tipo)` aplica a resistência.
  4. `died` (o divisor gera filhotes) ou `reached_end`.

### Ondas (`waves/`)
- **Nó:** `WaveSpawner` (`Node`). Dados em `WaveData` → `WaveGroup`.
- **Sinais:** `wave_started`, `spawn_requested(inimigo, caminho, mult_vida)`, `wave_spawned`, `called_early(bônus)`, `all_spawned`.
- **Não cria inimigos:** só emite `spawn_requested`; a cena cria.
- **Ordem:**
  1. A 1ª onda espera `call_next()`.
  2. Cada grupo espera `delay` e solta um a cada `interval`.
  3. `wave_spawned` → conta `time_between` → próxima onda.

### Sensação e sons (`fx/`, `sfx/`)
- `ScreenShake` (trauma²), `Explosion`, `DamageNumber`.
- `Sfx` (autoload): 12 players em rodízio, com `min_gap_ms` para não repetir o mesmo som.

### A cena liga tudo (`game/main.gd`)
- `spawn_requested` → cria o `Enemy` → liga `died`, `reached_end` e `damaged`.
- `died` → dinheiro. `reached_end` → `Base.take()` → tremor.
- `placed` → liga `fired` e `projectile_spawned` → `impact` → explosão.
- `routes_changed` → refaz as rotas.
- `all_spawned` sem inimigo vivo → vitória. `Base.destroyed` → derrota.
- Pausa: `Engine.time_scale = 0`; a construção continua.

## Como copiar

- **Torres e inimigos:** copie `enemies/` + `towers/`.
  1. Ponha os inimigos no grupo `enemies` (automático).
  2. Crie torres com `data` e `projectile_parent`.
- **Ondas:** `waves/` e ligue `spawn_requested` à função que cria o inimigo.
- **Construção na grade:** `map/` + `build/` + `towers/` + `enemies/`.
- **Labirinto:** some o `MazeRouter`. Passe ele ao `Builder` com `route_starts` e `route_goal`.
- **Para tudo:** rode `tools/setup_input.gd` para criar as ações.

## Ferramentas (`tools/`)

- `setup_input.gd`: cria as ações.
- `build_data.gd`: recria `map/tiles.tres`, `data/` e as fases. **Sobrescreve** mudanças feitas à mão.
- `smoke_test.gd`: testa inimigos, torres, alvos, suporte, área, ondas, bônus, estrelas, labirinto e construção.

Para rodar cada uma:

```
godot --headless --path . -s res://tools/setup_input.gd
godot --headless --path . -s res://tools/build_data.gd
godot --headless --path . -s res://tools/smoke_test.gd
```

## Janela e tela cheia

- Abre maximizada (Display > Window > Size > Mode = Maximized).
- **F11** liga e desliga a tela cheia: autoload `ScreenMode` (`screen_mode/`), ação `toggle_fullscreen`. Se a ação faltar, ele mesmo cria.
- O jogo é desenhado na resolução da janela (`canvas_items`), então fica nítido acima de HD (1080p, 1440p, 4K). O tamanho do `viewport` é só a base das posições e do HUD.
- A janela maximizada raramente é 16:9: sobra espaço dos lados, que mostra mais do cenário (`aspect = expand`).

## Limitações

- Sem salvar: as estrelas das fases não ficam guardadas.
- Sem menu de pausa (a pausa só para o tempo).
- Classes com nome igual a outros projetos: `Enemy`, `EnemyData`, `Hud`, `Projectile`, `WaveSpawner`, `WaveData`, `WaveGroup`, `ScreenShake`, `DamageNumber`, `UiKit`, `Wallet`.
- Lista de toda a biblioteca: [../OBSERVACOES.md](../OBSERVACOES.md).
