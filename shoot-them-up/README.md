# shmup

Shoot 'em up 2D com a tela rolando (Godot 4.7, GDScript tipado). Rode com F5: é uma fase curta com chefe no final.

**Rolagem vertical ou horizontal:** no nó `Playfield` da cena `level/demo_stage.tscn`, mude `direction`. O resto se ajusta sozinho.

**Para entender o código:** cada pasta tem um `COMO_FUNCIONA.md` curto. Comece por `playfield/` e `bullets/`.

## O que tem

- **Nave:**
  - 8 direções, sem sair da tela;
  - tiro contínuo segurando o botão;
  - modo foco: lenta e mostra o ponto de colisão;
  - colisão de 2,5 px num desenho de ~20 px;
  - vidas, invencibilidade piscando ao renascer, bombas que apagam os tiros;
  - raspão: tiro que passa perto sem acertar dá pontos.
- **Armas:**
  - nível de tiro 1 → 3 com o item P (1 tiro, 3 tiros, leque); cai ao morrer;
  - item W troca a arma: espalhado, laser e míssil teleguiado (o item alterna enquanto cai);
  - item O: ajudantes que acompanham a nave e atiram junto (chegam mais perto no foco).
- **Inimigos** (Resource):
  - entram em formação seguindo um `Path2D` (fila, lado a lado, espelhado);
  - passa reto, mira no jogador, para e atira, torreta presa ao chão, solta item.
- **Roteiro da fase** (Resource): linha do tempo com a hora, o lado e a formação de cada entrada.
- **Padrões de tiro** (Resource):
  - reto, mirado, leque, círculo, espiral e onda; vários juntos = combinados;
  - tiros que aceleram ou fazem curva;
  - milhares de tiros sem criar nós (1500 tiros: ~4 ms por frame);
  - cores vivas com borda escura e miolo branco, num fundo escuro e pouco saturado.
- **Chefe:**
  - barra de vida dividida em 3 fases, cada uma com padrões próprios e tempo limite;
  - duas asas que quebram separadamente.
- **Fase:**
  - fundo em 5 camadas de paralaxe;
  - multiplicador que cresce enquanto não morre, recorde salvo;
  - tela de resultado com pontos, raspões e vidas.
- **Sensação:**
  - explosões e tremor na tela, chefe piscando;
  - câmera lenta curta ao derrotar o chefe;
  - som de tiro que não cansa (curto, com variações, baixa sozinho quando toca sem parar).

## Controles

| Ação | Teclado | Controle |
|---|---|---|
| Mover | setas / WASD | analógico esquerdo / direcional |
| Atirar (segure) | Z ou J | A ou RT |
| Foco (segure) | Shift ou L | X ou RB |
| Bomba | X ou K | B |
| Jogar de novo (resultado) | Enter | Start |
| **Debug:** invencível | F1 | |
| **Debug:** pular para o chefe | F2 | |
| **Debug:** mostrar colisões e caminhos | F3 | |

## A demo

- ~52 s de inimigos, depois o aviso e o chefe.
- Itens pelo caminho: P (5 s), W (19 s), O (31 s e 42 s), B (47 s).
- O mesmo roteiro funciona nas duas direções.

## Pastas

Cada pasta tem script, cena e dados juntos. Para usar em outro jogo, copie a pasta e as de que ela depende.

| Pasta | O que é | Precisa de |
|---|---|---|
| `playfield/` | `Playfield`: área do jogo; gira 90° na rolagem horizontal | nada |
| `scroll/` | `ScrollLayer`: camada do fundo que rola (paralaxe) | nada |
| `bullets/` | `ShotPool`: tiros reaproveitados, colisão por distância, raspão | alvos num grupo com `hit_radius`, `can_be_hit()`, `take_hit()` |
| `patterns/` | `BulletPattern` (Resource) e `PatternEmitter`; `.tres` dos padrões | `bullets/` |
| `fx/` | `Explosions`, `ScreenShaker`, `SlowMotion`, `FlashOnHit` (independentes) | nada |
| `weapons/` | `ShipWeapon` (Resource) e `ShipGun` (tiros, mísseis, laser); `.tres` das armas | `bullets/` |
| `wingman/` | `Wingman`: ajudante que segue e atira | `weapons/` |
| `ship/` | `Ship`: a nave | `weapons/`, `wingman/`, `items/`, ações do Input Map |
| `items/` | `PowerItemData` (Resource) e `PowerItem`; `.tres` dos itens | `weapons/` |
| `enemies/` | `EnemyShipData` (Resource) e `EnemyShip`; `.tres` dos inimigos | `patterns/`, `fx/`, `items/` |
| `stage/` | `StageScript`, `StageEvent`, `Formation` (Resources), `StageDirector`; `paths/` com os Path2D | `enemies/`, `playfield/` |
| `boss/` | `BossData`, `BossPhase` (Resources), `BossShip`, `BossPart`; `boss.tscn` | `patterns/`, `fx/` |
| `score/` | `ScoreBoard`: pontos, multiplicador, raspões, recorde (ConfigFile) | nada |
| `sfx/` | autoload `Sfx`: sons gerados por código | autoload `Sfx` |
| `level/` | fase de demonstração, HUD, resultado, debug de colisões | tudo acima |

### Criar sem mexer no código

- **Padrão de tiro:** duplique um `.tres` de `patterns/` e mude os valores.
- **Inimigo:** duplique um `.tres` de `enemies/` (comportamento, vida, cor, padrões, item).
- **Caminho:** duplique uma cena de `stage/paths/` e edite a curva no editor. O ponto (0, 0) é a entrada.
- **Fase:** edite `stage/demo_stage_script.tres` (hora, formação, lado, espelhar, item do último).
- **Chefe:** edite as fases em `boss/boss.tres`; as asas ficam em `boss/boss.tscn`.
- **Arma:** duplique um `.tres` de `weapons/` e ponha na lista de `items/weapon.tres`.

## Input Map

`move_left`, `move_right`, `move_up`, `move_down`, `shoot`, `focus`, `bomb`, `restart`, `debug_invincible`, `debug_boss`, `debug_hitboxes`, `toggle_fullscreen`.
Para recriar: `godot --headless --path . -s res://tools/setup_input.gd`.

## Colisão: grupos (sem camadas de física)

Os tiros não usam física: medem a distância entre círculos.

| Grupo | Quem está nele | Quem procura nele |
|---|---|---|
| `shmup_player` | a nave | tiros inimigos (`EnemyShots`) |
| `shmup_enemy` | inimigos, chefe e partes do chefe | tiros do jogador, laser, bomba |
| `shmup_path` | caminhos criados pelo roteiro | debug (F3) |

## Autoload

`Sfx` (som): nenhum componente chama; quem chama é `level/demo_stage.gd`, pelos sinais. `ScreenMode`: tela cheia com F11.

## Tela

640x360, esticada com `canvas_items` (abre maximizada; F11 = tela cheia).
- **Vertical:** área de 288x360 no meio; HUD nas faixas dos lados.
- **Horizontal:** área na tela toda; HUD nos cantos.

## Ferramentas (`tools/`)

```
godot --headless --path . -s res://tools/setup_input.gd     # ações do Input Map
godot --headless --path . -s res://tools/make_resources.gd  # .tres de padrões, armas, itens, inimigos e chefe
godot --headless --path . -s res://tools/build_scenes.gd    # caminhos, cenas, roteiro da fase e a fase
godot --headless --path . -s res://tools/smoke_test.gd      # testa as mecânicas (56 testes)
```

Atenção: `make_resources.gd` e `build_scenes.gd` sobrescrevem os arquivos. Depois de editar algo no editor, não rode o gerador correspondente.

## Janela e tela cheia

- Abre maximizada (Display > Window > Size > Mode = Maximized).
- **F11** liga e desliga a tela cheia: autoload `ScreenMode` (`screen_mode/`), ação `toggle_fullscreen`. Se a ação faltar, ele mesmo cria.
- O jogo é desenhado na resolução da janela (`canvas_items`), então fica nítido acima de HD (1080p, 1440p, 4K). O tamanho do `viewport` é só a base das posições e do HUD.
- A janela maximizada raramente é 16:9: aparecem faixas pretas dos lados ou em cima (`aspect = keep`). Em tela cheia num monitor 16:9, não.

## Limitações

- Uma fase só; sem menu, pausa ou continue.
- Som só com bipes gerados por código; sem música.
- Ajudantes em posição fixa ao lado da nave (não seguem o rastro).
- Os inimigos não têm laser; os tiros são só círculos e "grãos".
- Nenhuma classe colide com os outros projetos. O autoload `Sfx` tem o mesmo nome em quase todos (ao juntar, fique com um).
