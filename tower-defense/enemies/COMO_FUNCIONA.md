# enemies — inimigos

## O que faz
- Inimigo que segue uma rota, com barra de vida.
- Lentidão e queimadura.
- Resistência a um tipo de dano, voo e divisão ao morrer.

## Arquivos
- `enemy_data.gd` — `EnemyData` (Resource): vida, velocidade, dinheiro, defesa, voo, divisão, visual.
  - Também tem os tipos de dano (`DamageType`) e `draw_body()` (desenho).
- `enemy.gd` — `Enemy`: anda, leva dano, efeitos, desenho.

## Como funciona
1. Quem cria chama `setup(dados, mult_vida)` e depois `set_route(pontos)`.
2. Anda de ponto em ponto. `remaining()` = distância até a base (as torres usam para "primeiro").
3. `take_damage(valor, tipo)`: multiplica pela resistência e tira vida.
4. Efeitos (fica o mais forte):
   - lentidão: `apply_slow(0.4, 2 s)` = 40% mais lento;
   - queimadura: `apply_burn(dano/s, tempo)`.
5. Os números de dano vêm somados a cada 0,2 s (sinal `damaged`), para não poluir.
6. Sinais: `died` (morreu), `reached_end` (chegou na base).
7. Dividir: quem ouve `died` cria os filhotes e chama `copy_route()`.

## Para mudar
- Inimigos: `data/enemies/*.tres`.
- Resistência: `resist_type` + `resist` (0,75 = leva só 25%).
- Voador: `flying` (vai reto até a base).

## Precisa de
- Nada. (As torres acham os inimigos pelo grupo `enemies`.)
