# rpg

Sistemas de RPG reutilizáveis, testados numa vila vista de cima (Godot 4.7, GDScript tipado). Rode com F5.

**Para entender o código:** cada pasta tem um `COMO_FUNCIONA.md` curto. Comece por `stats/`.

## O que tem

- **Personagem:**
  - atributos em Resource;
  - XP e nível com curva ajustável, e pontos para distribuir;
  - ficha mostrando de onde vem cada ponto;
  - efeitos de status com ícone e tempo.
- **Itens:**
  - itens em Resource;
  - inventário em grade com arrastar, empilhar e dividir;
  - 4 espaços de equipamento;
  - raridade com cor e atributos sorteados;
  - dica que compara com o equipado;
  - poções;
  - itens no chão.
- **Economia:**
  - loja (a venda paga menos);
  - forja que mostra o que falta;
  - baú.
- **Casas:** todas têm interior; os NPCs também entram (loja, forja, taverna à noite).
- **Habilidades:**
  - árvore com pré-requisitos;
  - ativas com mana e recarga (teclas 1 a 4);
  - passivas.
- **Missões:**
  - derrotar, coletar, falar e entregar;
  - diário;
  - "!" e "?" sobre o NPC;
  - recompensas;
  - missão que só aparece depois de outra.
- **Mundo:**
  - relógio com rotina dos NPCs;
  - reputação, que muda preços e falas;
  - conversa simples;
  - inimigos com nível e tabela de loot.
- **Salvar e carregar** tudo (F5 / F9).

## Controles

| Ação | Tecla |
|---|---|
| Andar | WASD / setas |
| Atacar | Espaço |
| Falar, abrir baú | E |
| Habilidades | 1, 2, 3, 4 |
| Poção de vida | Q |
| Ficha e mochila | I (ou C, Tab) |
| Árvore de habilidades | K |
| Diário de missões | J |
| Fechar janela | Esc |
| Salvar / carregar | F5 / F9 |
| **Debug: +1 nível, +200 moedas, itens** | F1 |
| Debug: +1 hora | F2 |

Na mochila:
- **Arrastar:** move a pilha. **Shift:** metade. **Ctrl:** 1 unidade.
- **Clique direito:** usa, equipa ou desequipa. Na loja, vende.

## A demo

| Quem | Onde | O que faz |
|---|---|---|
| Marta | loja | Compra e vende. Recebe a carta. |
| Bruno | forja | Crafting. Alvo do "recado". |
| Lia | praça / portão | Missões: Gosma demais → Lobos na trilha (nível 2). |
| Velho Tomé | praça / taverna | Missões: Recado → Carta para a Marta → Seda para o inverno. |
| Baú | dentro da sua casa | Guarda itens. |
| Portas | 6 prédios | Ande até a porta para entrar (fade). Saia pelo tapete "Sair". |
| Campos (leste) | atrás do portão | Slimes (Nv 1–2), lobos (Nv 2–4), aranhas (Nv 3–5). |

## Fórmulas (para ajustar)

**XP:**
- Para passar do nível n: `round(base_xp × n ^ exponent)`.
- Padrão (40 e 1,6): 40, 121, 232, 365, 525...
- Arquivo: `data/level_curve.tres`.

**Pontos:**
- 3 de atributo e 1 de habilidade por nível.
- Cada ponto vale: força +1, defesa +1, agilidade +1, vida +6, mana +4.

**Atributo final:**
- `base + crescimento × (nível − 1) + pontos + equipamento + passivas + status`.

**Dano recebido:**
- `max(1, golpe − defesa × 0,5)`.
- Chance de desviar: `agilidade × 1%` (máx. 35%).

**Ataque:**
- Golpe = `força × (0,9 a 1,1)`.
- Habilidade = `força × power`.
- Velocidade de andar: `150 × (1 + agilidade × 1%) × lentidão`.

**Preços:**
- Comprar: `preço × reputação`.
  - Desconfiada ×1,3 · Neutra ×1 · Amigável ×0,9 · Heroica ×0,8.
- Vender: `preço × 0,4 × reputação`.
  - Desconfiada ×0,8 · Neutra ×1 · Amigável ×1,1 · Heroica ×1,25.
  - Equipamento: também `× (0,75 + 0,5 × qualidade do sorteio)`.

**Reputação** (−100 a 100):
- Desconfiada < −20 ≤ Neutra < 25 ≤ Amigável < 60 ≤ Heroica.
- Sobe com as missões.

**Inimigos:**
- XP = `xp_base + xp_per_level × (nível − 1)`.
- Atributos crescem por nível (`StatsData` do inimigo).
- Loot: cada linha da tabela é sorteada sozinha.

**Relógio:**
- 1 s real = 2 min no jogo (1 dia = 12 min).
- `minutes_per_second` no nó `Clock`.

**Ao desmaiar:** volta para casa e perde 10% das moedas.

## Pastas

| Pasta | O que é | Precisa de |
|---|---|---|
| `stats/` | `CharacterStats`, `StatsData`, `LevelCurve`, `StatusEffects` | nada |
| `items/` | `ItemData`, `ItemStack`, `LootTable`, `Pickup`, `ItemUse` | `stats/`; camadas 2 e 4 (Pickup) |
| `inventory/` | `Inventory`, `Equipment` | `items/`, `stats/` |
| `economy/` | `Wallet`, `Shop`, `Crafting`, receitas | `items/`, `inventory/` |
| `skills/` | `SkillTree`, `SkillBar`, `SkillData` | `stats/`; ações `skill_1`–`skill_4` |
| `quests/` | `QuestLog`, `QuestData`, `QuestMarker` | `items/` (o resto é opcional) |
| `world/` | `GameClock`, `NpcRoutine`, `Reputation`, `Npc`, `Chest`, `Interactable` | camada 4; ação `interact` |
| `combat/` | `Enemy`, `EnemySpawner`, `Projectile` | `stats/`, `items/`; camadas 1, 2, 3 |
| `save/` | `SaveGame` | nada |
| `ui/` | janelas, HUD, arrastar e soltar | os sistemas que cada janela mostra |
| `game/` | demo: jogador, mapa, cena principal | tudo; autoload `Sfx` |
| `sfx/` | sons gerados por código | autoload `Sfx` |
| `data/` | todos os `.tres` | — |

- **Input Map:**
  - movimento: `move_left`, `move_right`, `move_up`, `move_down`;
  - ações: `attack`, `interact`, `skill_1`, `skill_2`, `skill_3`, `skill_4`, `potion`;
  - janelas: `inventory`, `skills`, `journal`, `cancel`;
  - salvar: `quick_save`, `quick_load`;
  - debug: `debug_give`, `debug_time`.
- **Camadas de colisão:**

  | Camada | Uso |
  |---|---|
  | 1 | mundo |
  | 2 | jogador |
  | 3 | inimigos |
  | 4 | interação (NPC, baú, itens no chão) |

- **Autoload:** só `Sfx`. Os sistemas não usam; só `game/main.gd`.

## Como funciona

Resumo por mecânica. Detalhes no `COMO_FUNCIONA.md` de cada pasta.

### Atributos, nível e status (`stats/`)
- **Nós:** `CharacterStats` (`Node`), com dados em `StatsData` e `LevelCurve`, e `StatusEffects` (`Node`).
- **Sinais:**
  - `CharacterStats`: `changed`, `hp_changed`, `mp_changed`, `xp_changed`, `leveled_up`, `damaged`, `died`.
  - `StatusEffects`: `applied`, `expired`, `ticked`, `changed`.
- **Valor final:** base (pelo nível) + pontos distribuídos + modificadores.
  - Cada sistema manda os seus com `set_modifier(fonte, {...})`.
  - As fontes são `equip`, `passives` e `status`.
- **`take_hit()`:**
  1. Chance de desviar pela agilidade.
  2. Defesa reduz o dano.
  3. `damaged`.
  4. HP zerou → `died`.
- **`add_xp()`:** sobe quantos níveis couber → `leveled_up` → dá pontos.

### Itens, inventário e equipamento (`items/`, `inventory/`)
- **Objetos:**
  - `ItemData` (Resource) e `ItemStack` (item + quantidade + atributos sorteados).
  - `LootTable` sorteia o loot.
  - `Pickup` (`Area2D` na camada 4) → `collected`.
- **Inventory** (`Node`, sinal `changed`):
  - `add_item()` junta nas pilhas iguais e depois usa os espaços vazios;
  - `transfer()` move, divide, junta ou troca.
- **Equipment** (`Node`, sinal `changed`): `equip()` devolve o que estava no lugar e manda a soma para `CharacterStats` como fonte `equip`.

### Economia (`economy/`)
- **Wallet:** sinal `changed`.
- **Shop:**
  - compra = preço × reputação;
  - venda = preço × `sell_ratio` × qualidade do sorteio.
- **Crafting:** `missing()` mostra o que falta; `craft()` gasta e cria (se não couber, devolve tudo).

### Habilidades (`skills/`)
- **Nós:** `SkillTree` e `SkillBar` (`Node`). Dados em `SkillData`.
- **Sinais:** `SkillTree.learned_skill` / `changed`; `SkillBar.used` / `failed` / `changed`.
- **Ordem:**
  1. `can_learn()` confere pré-requisitos, nível e pontos.
  2. As passivas viram a fonte `passives`.
  3. `SkillBar.try_use(i)` confere recarga e mana → `used`.
  4. O jogador faz o efeito: área, projétil, cura ou buff.

### Missões (`quests/`)
- **Nós:** `QuestLog` (`Node`) e `QuestMarker` (`Node2D`, o "!" e o "?"). Dados em `QuestData`.
- **Sinais:** `accepted`, `objective_done`, `completed`, `changed`.
- **Ordem:**
  1. Estados: bloqueada → disponível → ativa → pronta → concluída.
  2. O jogo avisa com `notify_kill(id)` e `notify_talk(id)`. "Coletar" conta direto no inventário.
  3. `turn_in()` dá XP, moedas, itens e reputação.

### Mundo (`world/`)
- **GameClock:** sinais `minute_changed`, `hour_changed`, `day_changed`.
- **NpcRoutine:** a cada hora, vai ao passo da agenda → `moving` → `arrived`. Pode entrar por uma porta.
- **Reputation:** sinal `changed`; `tier()` escolhe as falas e os preços.
- **Interação:**
  1. O `Interactor` (`Area2D` no jogador) acha o `Interactable` mais perto → `target_changed`.
  2. E → `interact()` → `interacted`.
  3. `Npc.talk_requested`, `Chest.opened`, `Door.used`.
- **Door:** só avisa `used`; quem faz o fade e o teleporte é `main.gd`.

### Combate (`combat/`)
- **Nós:** `Enemy` (`CharacterBody2D` com `CharacterStats`), `EnemySpawner`, `Projectile`.
- **Sinais:** `Enemy.hurt` / `died`; `EnemySpawner.spawned`.
- **Ordem:**
  1. O inimigo passeia; o jogador chega a `aggro_radius` → persegue.
  2. No alcance → `receive_hit()` no alvo.
  3. `died` → a cena dá XP, moedas e loot.

### Salvar (`save/`)
- **Nó:** `SaveGame`, com uma lista `targets` de nós que têm `to_dict()` e `from_dict()`.
- **Sinais:** `saving(data)` e `loading(data)`, para dados extras, e depois `saved` / `loaded`.
- Os itens são salvos pelo caminho do `.tres` + os atributos sorteados.

### Interface (`ui/`)
- Cada `GameWindow` recebe os componentes em `setup()` e se atualiza pelos sinais deles.
- Uma janela aberta pausa o jogo; a UI usa `PROCESS_MODE_ALWAYS`.
- **SlotView:** sinais `activated` (clique direito) e `moved` (arrastar). A cena decide: usar, equipar ou vender.

### A cena liga tudo (`game/main.gd`)
- `spawned` → liga `died` do inimigo → XP, loot e `quest_log.notify_kill()`.
- `talk_requested` → conversa / loja / missões.
- `Door.used` → fade + teleporte + câmera presa no cômodo.
- `minute_changed` → cor do `CanvasModulate` (dia e noite).
- `stats.died` → volta para casa e perde 10% das moedas.
- `saving` / `loading` → posição do jogador.

## Como copiar

- **Atributos e nível:** copie `stats/`.
  1. Ponha um `CharacterStats` no personagem.
  2. Crie um `StatsData` e uma `LevelCurve`.
- **Inventário:** `stats/` + `items/` + `inventory/`. Para a interface, some `ui/`.
- **Missões:**
  1. Copie `quests/` + `items/`.
  2. Chame `notify_kill` e `notify_talk` nos eventos do seu jogo.
- **Salvar:** `save/` e ponha na lista `targets` os nós com `to_dict()` / `from_dict()`.
- **Para tudo:** rode `tools/setup_input.gd` para criar as ações.

## Ferramentas (`tools/`)

- `setup_input.gd`: cria as ações.
- `build_data.gd`: recria `data/` e `game/player.tscn`. **Sobrescreve** suas mudanças nos `.tres`.
- `smoke_test.gd`: testa os sistemas (atributos, status, itens, inventário, loja, forja, habilidades, missões, relógio, save).

Para rodar cada uma:

```
godot --headless --path . -s res://tools/setup_input.gd
godot --headless --path . -s res://tools/build_data.gd
godot --headless --path . -s res://tools/smoke_test.gd
```

O save fica em `user://rpg_save.json`.

## Janela e tela cheia

- Abre maximizada (Display > Window > Size > Mode = Maximized).
- **F11** liga e desliga a tela cheia: autoload `ScreenMode` (`screen_mode/`), ação `toggle_fullscreen`. Se a ação faltar, ele mesmo cria.
- O jogo é desenhado na resolução da janela (`canvas_items`), então fica nítido acima de HD (1080p, 1440p, 4K). O tamanho do `viewport` é só a base das posições e do HUD.
- A janela maximizada raramente é 16:9: aparecem faixas pretas dos lados ou em cima (`aspect = keep`). Em tela cheia num monitor 16:9, não.

## Limitações

- Diálogo só com falas simples (para escolhas, use `dialogo/`).
- Sem minimapa.
- Classes com nome igual a outros projetos: `Player`, `Enemy`, `EnemyData`, `Hud`, `Pickup`, `Projectile`, `ItemData`, `ItemIcon`, `Inventory`, `RecipeData`, `StatusEffects`, `StatusEffectData`, `SkillBar`, `SkillData`, `Door`, `Chest`, `Interactable`, `DamageNumber`, `UiKit`, `Wallet`.
- Lista de toda a biblioteca: [../OBSERVACOES.md](../OBSERVACOES.md).
