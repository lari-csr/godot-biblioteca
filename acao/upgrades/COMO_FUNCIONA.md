# Melhorias entre ondas

**O que faz:** entre ondas, mostra 3 melhorias para escolher uma.

## Arquivos
- `upgrade_data.gd`: os dados de uma melhoria (`UpgradeData`).
- `upgrade_menu.gd`: a tela de escolha (`UpgradeMenu`).
- `damage.tres`, `speed.tres`, `health.tres`.

## Como funciona
1. `open()` → embaralha a lista `upgrades` e mostra as 3 primeiras.
2. Pausa o jogo e mostra o mouse.
3. Escolha com clique, teclas 1 a 3 ou controle.
4. Emite `chosen(melhoria)`, despausa e esconde o mouse.
5. **A fase** chama `player.apply_upgrade(melhoria)`.

## Tipos (`Kind`)
| Tipo | `amount` |
|---|---|
| DAMAGE | fração de dano a mais (0.2 = +20%) |
| SPEED | fração de velocidade a mais |
| MAX_HEALTH | corações a mais |

## Melhoria nova
Duplique um `.tres` e ponha na lista `upgrades` do menu.

## Precisa de
Nada.
