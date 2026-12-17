# Ondas

**O que faz:** faz os inimigos surgirem em ondas, cada uma mais difícil.

## Arquivos (dados, de dentro para fora)
- `wave_group.gd`: um grupo (qual inimigo, quantos, intervalo, atraso).
- `wave_data.gd`: uma onda (vários grupos ao mesmo tempo).
- `wave_set.gd`: a lista de ondas e quanto a dificuldade sobe.
- `waves.tres`: as ondas do jogo.
- `wave_spawner.gd`: o nó que roda tudo.

## Como funciona
1. `start_countdown()` → conta 3, 2, 1 (sinal `countdown_changed`).
2. `_begin_wave()` → monta uma fila com o horário de cada inimigo.
3. Chegou a hora de um inimigo → aparece um **aviso no chão** (um círculo que fecha).
4. O aviso acabou → o inimigo surge (`enemy_spawned`).
5. Fila vazia e ninguém vivo → `wave_cleared`.
6. **A fase** decide o que vem depois (menu de melhorias e a próxima contagem).

## Dificuldade
A cada onda `n`, sobe:
- a vida (`health_growth`);
- a velocidade (`speed_growth`, até `max_speed_mult`);
- a quantidade (`count_growth`).

Depois da última onda, ela se repete, cada vez mais difícil.

## Onde surge
`_free_point()` sorteia um ponto sem parede e longe do jogador (`min_distance_to_target`).

## Para mudar
Abra `waves.tres` no Inspetor e edite as ondas e os grupos.

## Precisa de
A pasta `enemies/`.
