# waves — ondas

## O que faz
- Ondas em Resource: grupos de inimigos com quantidade, intervalo, espera e caminho.
- Contagem até a próxima onda e bônus por chamar mais cedo.

## Arquivos
- `wave_group.gd` — `WaveGroup`: 1 tipo de inimigo, quantos, intervalo, espera, caminho.
- `wave_data.gd` — `WaveData`: grupos, multiplicador de vida, bônus ao fim. `summary()` para a prévia.
- `wave_spawner.gd` — `WaveSpawner`: solta as ondas.

## Como funciona
1. A 1ª onda espera o jogador (`call_next()`).
2. Durante a onda, cada grupo espera `delay` e solta 1 a cada `interval`.
3. Não cria inimigos: avisa `spawn_requested(inimigo, caminho, mult_vida)`.
4. Quando termina de soltar (`wave_spawned`), conta `time_between` segundos e começa a próxima.
5. Chamar durante a contagem: bônus = segundos que faltam × `early_bonus_per_second`.
6. `all_spawned`: soltou a última. A vitória é quando também não sobra inimigo vivo.
7. `skip()` (debug): para de soltar a onda atual ou começa a próxima.

## Para mudar
- Ondas: `data/waves/*.tres`. Ordem: `waves` da fase (`game/level_*.tscn`).
- `path`: índice do caminho (fase com caminho) ou da entrada (labirinto).

## Precisa de
- `enemies/` (só o `EnemyData`).
