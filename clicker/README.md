# clicker

Jogo incremental em Godot 4.7, escrito em GDScript tipado. Rode com F5. O progresso salva sozinho.

**Para entender o código:** cada pasta tem um `COMO_FUNCIONA.md` curto. Comece por `economy/`.

## O que tem

- **Núcleo:**
  - clique com animação e número subindo;
  - ganho por segundo;
  - números enormes sem estourar ("1,5 mil", "2,3 mi", "4,1 bi" ou notação científica).
- **Melhorias:**
  - geradores em Resource, com preço que cresce;
  - comprar ×1, ×10 ou o máximo;
  - melhorias de clique ou de gerador, que aparecem ao atingir marcos;
  - botão escurecido mostrando "faltam X".
- **Progresso:**
  - salva a cada 5 s;
  - ganho offline, com a tela "enquanto você estava fora";
  - prestígio;
  - conquistas com aviso na tela;
  - estatísticas.
- **Eventos:** estrela de bônus em lugar aleatório e combo de cliques rápidos.
- **Sensação:**
  - partículas e números flutuando;
  - som de clique com variação de tom;
  - tremor ao comprar algo caro.

## Controles

| Ação | Tecla |
|---|---|
| Clicar no cristal | mouse ou Espaço (controle: A) |
| Quantidade da compra (×1 / ×10 / Máx) | B ou os botões (controle: Y) |
| **Debug: tempo ×1 / ×10 / ×100** | F1 |
| **Debug: ganhar pontos** | F2 |
| Debug: simular 1 h fora | F3 |
| Debug: bônus agora | F4 |

## Fórmulas (para ajustar o equilíbrio)

Os números ficam em `data/config.tres`, nos geradores e nas melhorias. Abra no Inspector.

**Preço de um gerador** (a unidade nº k, contando a partir de 0):
- `preço = base_cost × cost_growth^k`
- Comprar n de uma vez soma a progressão: `base_cost × r^k × (r^n − 1) / (r − 1)`, com r = `cost_growth`.
- Máximo que dá para comprar: `n = floor( log_r( dinheiro × (r − 1) / preço_da_próxima + 1 ) )`.
- Padrão: `cost_growth = 1,15` (cada unidade custa 15% a mais).

**Produção por segundo de um gerador:**
- `base_production × quantidade × melhorias_do_gerador × melhorias_de_tudo × global × bônus_temporário`

**Valor do clique:**
- `click_base × melhorias_de_clique × global × bônus_de_clique × combo`
- Mais `% da produção/s`, vindo das melhorias "Eco do cristal" e "Ressonância".

**Global** (vale para clique e produção):
- `(1 + pontos_de_prestígio × prestige_bonus) × (1 + conquistas × achievement_bonus)`
- Padrão: +10% por ponto de prestígio e +2% por conquista.

**Prestígio:**
- `total = floor( prestige_scale × (ganho_desde_sempre / prestige_base) ^ prestige_exponent )`
- Ganho ao recomeçar: `total − pontos que já tem`.
- Padrão: base 1 mi e expoente 0,5 (raiz quadrada).
  - 1 mi dá 1 ponto, 100 mi dão 10, 1 tri dá 1.000.
- Expoente menor significa prestígio mais lento.

**Offline:**
- `produção/s × min(tempo fora, offline_max_hours) × offline_efficiency`
- Padrão: 50%, até 8 h.
- A tela só aparece com mais de 60 s fora.

**Combo** (nó `ComboCounter`):
- `1 + min((cliques − min_clicks + 1) × bonus_per_click, max_bonus)`
- Padrão: começa no 5º clique, +4% por clique, até ×2,5.
- Zera se passar 0,45 s sem clicar.

**Bônus** (nó `BonusSpawner` e `data/bonuses/`):
- Aparece a cada 40 a 100 s e fica 12 s na tela.
- Tipos padrão:

  | Bônus | Peso | Efeito |
  |---|---|---|
  | Frenesi | 3 | produção ×7 por 30 s |
  | Dedo de ouro | 1,5 | clique ×10 por 15 s |
  | Sorte grande | 2 | 10 min de produção na hora (mínimo 50) |

**Melhorias de gerador** (criadas por `tools/build_data.gd`):

| Nível | Aparece com | Preço | Efeito |
|---|---|---|---|
| II | 10 unidades | 20 × base_cost | ×2 |
| III | 25 unidades | 250 × base_cost | ×2 |
| IV | 50 unidades | 5.000 × base_cost | ×3 |
| V | 100 unidades | 500.000 × base_cost | ×4 |

**Revelar gerador:** ele aparece quando os pontos da rodada chegam a `base_cost × reveal_fraction` (0,5).

**Tremor** (nó `Main`, grupo Sensação):
- A compra é "cara" quando custa mais que `max(30 s de produção, 50 cliques)`.
- Força: `7 × (1 + min(log10(preço / limite), 1,5))`.

## Pastas

| Pasta | O que é | Precisa de |
|---|---|---|
| `numbers/` | `Big` (número grande), `NumberFormat` | nada |
| `economy/` | `Economy`, `GeneratorData`, `UpgradeData`, `EconomyConfig` | `numbers/` |
| `save/` | `SaveSystem`: salvar e ganho offline | `economy/` |
| `achievements/` | `AchievementData`, `AchievementTracker`, `Toast` | `economy/` |
| `events/` | `ComboCounter`, `BonusSpawner`, `BonusKind` | `numbers/` |
| `feel/` | `ClickTarget`, `FloatingText`, `BurstParticles`, `ScreenShake` | nada |
| `ui/` | painéis de loja, abas e tela offline | `economy/`, `achievements/` |
| `debug/` | `DebugKeys` | ações `debug_*`; `economy/`, `save/`, `events/` |
| `sfx/` | sons gerados por código | autoload `Sfx` |
| `game/` | a cena do jogo | tudo; ações `click_main`, `buy_amount` |
| `data/` | geradores, melhorias, conquistas e bônus (`.tres`) | — |

- **Input Map:**
  - jogo: `click_main`, `buy_amount`;
  - debug: `debug_speed`, `debug_points`, `debug_offline`, `debug_bonus`.
- **Autoload:** só `Sfx`. Os componentes não usam; só a cena do jogo.
- **Camadas de colisão:** nenhuma.

## Como funciona

Resumo por mecânica. Detalhes no `COMO_FUNCIONA.md` de cada pasta.

### Números grandes (`numbers/`)
- **Classes:** `Big` (mantissa de 1 a 10 + expoente; imutável) e `NumberFormat` (só funções estáticas).
- **Contas:**
  - somar alinha os expoentes;
  - multiplicar soma os expoentes;
  - `to_save()` / `Big.parse()` viram texto e voltam.

### Economia (`economy/`)
- **Nó:** `Economy` (`Node`). Dados: `EconomyConfig`, `GeneratorData`, `UpgradeData` (Resources).
- **Sinais:** `clicked`, `generator_bought`, `upgrade_bought`, `buffs_changed`, `prestiged`, `achievement_unlocked`, `state_reset`.
- **Ordem:**
  1. No `_process`, pontos += produção/s × tempo.
  2. `click()` → soma o valor do clique × combo → `clicked`.
  3. `buy(gerador, n)` → cobra a soma geométrica → `generator_bought`.
  4. Os multiplicadores ficam em cache; `mark_dirty()` recalcula.
  5. `do_prestige()` → zera a rodada → `prestiged`.

### Salvar e offline (`save/`)
- **Nó:** `SaveSystem` (`Node`, com `economy` no Inspector).
- **Sinais:** `saving(data)`, `saved`, `loaded`, `offline_returned`.
- **Ordem:**
  1. A cada `interval`, e ao fechar ou perder o foco: emite `saving` (para pôr dados extras).
  2. Grava `economy.to_dict()` + a hora em JSON → `saved`.
  3. Ao abrir: `from_dict()` → `loaded` → calcula o tempo fora → dá o ganho → `offline_returned`.

### Conquistas (`achievements/`)
- **Nós:** `AchievementTracker` e `Toast`. Dados em `AchievementData`.
- **Sinal:** `unlocked`.
- **Ordem:**
  1. A cada `interval`, olha o `progress()` de cada conquista.
  2. Chegou em 1 → `economy.unlock_achievement()` → `unlocked`.
  3. A cena chama `toast.show_message()`.

### Combo e bônus (`events/`)
- **ComboCounter** (`Node`):
  - Cada clique chama `register()` → sinal `combo_changed`.
  - Passou `window` sem clicar → `combo_ended`.
- **BonusSpawner** (`Control`):
  1. Espera um tempo sorteado → cria um `BonusItem` → `spawned`.
  2. Clicou → `collected(tipo, posição)`; não clicou → `missed`.
  3. A cena chama `economy.add_buff()`.

### Sensação (`feel/`)
- **ClickTarget** (`Control`): clique dentro do raio → encolhe e volta → sinal `pressed_at(posição)`.
- **Efeitos sem sinal:** `FloatingText.spawn()`, `BurstParticles.burst()` (um nó só) e `ScreenShake.shake()`.

### Interface (`ui/`)
- **Painéis:** `GeneratorPanel` e `UpgradePanel` leem o `economy` algumas vezes por segundo.
- **Sinais:** `bought`, `failed`, `amount_changed`, `revealed`. As opções emitem `notation_changed`, `sound_toggled`, `save_requested` e `reset_requested`.

### A cena liga tudo (`game/main.gd`)
- `pressed_at` → `combo.register()` → `economy.click()` → número + partículas + `Sfx` com tom variado.
- `bought` → som + partículas; compra cara → `ScreenShake`.
- `unlocked` → `Toast`.
- `collected` → buff.
- `offline_returned` → `OfflinePopup`.

## Como copiar

- **Só os números grandes:** copie `numbers/`.
- **A economia:**
  1. Copie `numbers/` e `economy/`.
  2. Crie um `EconomyConfig` com seus geradores.
  3. Ponha um nó `Economy` na cena.
- **Salvar e offline:** some `save/` e ligue o `economy` no Inspector do `SaveSystem`.
- **Game feel:** `feel/` funciona sozinho em qualquer jogo.
- **Para tudo:** rode `tools/setup_input.gd` para criar as ações.

## Ferramentas (`tools/`)

- `setup_input.gd`: cria as ações do Input Map.
- `build_data.gd`: recria `data/` e `game/main.tscn`. **Sobrescreve** o que você mudou nos `.tres`.
- `smoke_test.gd`: testa a lógica.

Para rodar cada uma:

```
godot --headless --path . -s res://tools/setup_input.gd
godot --headless --path . -s res://tools/build_data.gd
godot --headless --path . -s res://tools/smoke_test.gd
```

O save fica em `user://clicker_save.json`. Para apagar, use o botão em Opções.

## Janela e tela cheia

- Abre maximizada (Display > Window > Size > Mode = Maximized).
- **F11** liga e desliga a tela cheia: autoload `ScreenMode` (`screen_mode/`), ação `toggle_fullscreen`. Se a ação faltar, ele mesmo cria.
- O jogo é desenhado na resolução da janela (`canvas_items`), então fica nítido acima de HD (1080p, 1440p, 4K). O tamanho do `viewport` é só a base das posições e do HUD.
- A janela maximizada raramente é 16:9: aparecem faixas pretas dos lados ou em cima (`aspect = keep`). Em tela cheia num monitor 16:9, não.

## Limitações

- Sem exportação para a web (o preset está só no `base/`).
- Classes com nome igual a outros projetos: `FloatingText`, `ScreenShake`, `UpgradeData`.
- Lista de toda a biblioteca: [../OBSERVACOES.md](../OBSERVACOES.md).
