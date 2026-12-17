# Inimigos

**O que faz:** um script só para 4 tipos de inimigo. O que muda entre eles vem do arquivo de dados.

## Arquivos
- `enemy_data.gd`: os dados de um tipo (`EnemyData`).
- `enemy.gd` + `enemy.tscn`: o inimigo.
- `runner.tres` (corredor), `shooter.tres` (atirador), `tank.tres` (tanque), `kamikaze.tres`.

## Comportamentos (`behavior`)
| Comportamento | O que faz | Quem usa |
|---|---|---|
| CHASE | vai direto no jogador | corredor, tanque |
| KEEP_DISTANCE | fica a `preferred_distance`, anda de lado e atira | atirador |
| KAMIKAZE | corre, para perto, pisca e explode | kamikaze |

## Como funciona
1. No `_ready`, lê `data`: vida, raio, cor, lados do polígono e arma.
2. A cada frame, calcula a velocidade desejada pelo comportamento.
3. Soma a **separação**: empurra para longe dos vizinhos, para não se empilharem.
4. Encostou no jogador → chama `take_hit()` nele (dano de contato).
5. Levou tiro (`take_hit()`) → é empurrado, pisca branco, emite `damaged` e perde vida.
6. Morreu → emite `died`. **A fase** solta moedas e efeitos.

## Dificuldade
A onda preenche `health_mult` e `speed_mult` antes de o inimigo surgir.

## Inimigo novo
Duplique um `.tres` e mude comportamento, vida, cor, lados e arma.

## Precisa de
- Pastas `health/`, `hit_flash/`, `weapons/`, `bullets/`.
- Camada 3; colide com 1 e 3.
