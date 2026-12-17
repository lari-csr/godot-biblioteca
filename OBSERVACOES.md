# Observações da biblioteca

O que falta, o que só existe num projeto e o que dá problema ao juntar projetos. Revisado em 12/12/2026.

## Caminhos das pastas
- Não existe pasta `mecanicas/`. Cada mecânica fica direto na raiz do projeto.
  - Ex.: o pulo duplo fica em `plataforma/player/`, não em `plataforma/mecanicas/pulo/`.
- Algumas mecânicas não têm pasta própria e ficam dentro do jogador:
  - `plataforma/player/`: pulo duplo, parede, dash, coyote time;
  - `top-down/player/`: combo, bloqueio e parry.
- O índice com os caminhos certos está no [README.md](README.md), parte 2.

## Não existe em nenhum projeto
- Trocar teclas no jogo (remapear o Input Map pelas opções).
- Controles de toque para celular.
- Multiplayer local (tela dividida, dois controles) ou em rede.
- Física com `RigidBody2D`: objetos que rolam, corda, veículo. (Em 3D existe: `3d-basico/props/`.)
- Cutscene / sequência roteirizada.
- Neblina / fog of war.
- Nadar e água (no `plataforma/`).

## Só existe num projeto
| O quê | Onde | Não tem em |
|---|---|---|
| Salvar | `base`, `rpg`, `clicker`, `point-and-click`, `puzzle`, `cartas`, `dialogo`, `3d-basico`, `shoot-them-up` (só o recorde) | `acao`, `plataforma`, `top-down` (nem a masmorra), `tower-defense` (as estrelas das fases não ficam salvas) |
| Menu de pausa com botões | `base/ui/pause/`, `3d-basico/menu/` | os outros (`tower-defense` só para o tempo) |
| Música e sons em arquivo, com volumes separados | `base/autoloads/audio/` | os outros usam sons gerados por código |
| Exportar para a web | `base/` (preset + instruções no README) | todos os outros (o `3d-basico` usa o Compatibility para poder exportar, mas não tem o preset) |
| Idioma pt/en | `dialogo/` | os outros têm texto fixo em português |
| Conquistas | `clicker/achievements/` | — |
| Minimapa | `top-down/dungeon/` | fase de teste do `top-down`, `rpg` |
| Jogo 3D | `3d-basico/` | todos os outros são 2D |
| Diálogo com escolhas | `dialogo/` | `top-down` (só placa), `rpg` (conversa simples) |
| Tela rolando (shmup), padrões de tiro em Resource, formações em Path2D | `shoot-them-up/` | — |
| Esqueleto 2D, poses, animação procedural e IK | `rigging-2d/` | os personagens dos outros projetos são formas soltas, sem ossos |

## Incompleto
- A lista de antes foi feita em 12/12/2026:
  - som gerado por código em `acao`, `plataforma`, `top-down` e `3d-basico`;
  - `3d-basico`: menu, pausa, save, inimigos que pulam e desviam, navegação que se refaz com portas e caixas;
  - `plataforma`: inimigo que atira e chefe;
  - `top-down`: o aliado acha o caminho sozinho (sem teletransporte quando trava).
- Limites menores de cada projeto: seção "Limitações" do README dele.

## Juntar mecânicas de dois projetos
O Godot não aceita dois `class_name` iguais. Estes se repetem entre projetos; renomeie um antes de copiar:

| Classe | Projetos |
|---|---|
| `Player`, `Hud` | `acao`, `plataforma` (só `Player`), `rpg`, `top-down`, `tower-defense` (só `Hud`) |
| `Enemy` | `acao`, `rpg`, `top-down`, `tower-defense` |
| `EnemyData` | `acao`, `rpg`, `tower-defense` |
| `ItemData` | `base`, `point-and-click`, `rpg`, `top-down` |
| `ItemIcon` | `point-and-click`, `rpg`, `top-down` |
| `Pickup` | `acao`, `rpg`, `top-down` |
| `Projectile` | `rpg`, `top-down`, `tower-defense` |
| `Health` | `acao`, `top-down`, `3d-basico` |
| `HitFlash`, `HitStop` | `acao`, `top-down` |
| `StatusEffects`, `StatusEffectData`, `SkillBar`, `SkillData`, `Door`, `Chest` | `rpg`, `top-down` |
| `Interactable` | `rpg`, `top-down`, `3d-basico` |
| `Hitbox`, `Hurtbox`, `Torch` | `top-down`, `3d-basico` |
| `Interactor` | `rpg`, `3d-basico` |
| `WaveSpawner`, `WaveData`, `WaveGroup` | `acao`, `tower-defense` |
| `UpgradeData` | `acao`, `clicker` |
| `Inventory` | `base`, `rpg` |
| `InventoryBar` | `base`, `point-and-click` |
| `RecipeData` | `point-and-click`, `rpg` |
| `Checkpoint` | `base`, `plataforma` |
| `CardData` | `cartas`, `puzzle` |
| `Room` | `point-and-click`, `top-down` |
| `FloatingText` | `cartas`, `clicker` |
| `ScreenShake` | `clicker`, `tower-defense` |
| `DamageNumber`, `UiKit`, `Wallet` | `rpg`, `tower-defense` |

Também colide: o autoload `Settings` do `base/` com a classe `Settings` do `dialogo/`.
