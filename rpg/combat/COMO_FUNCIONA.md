# combat — inimigos

## O que faz
- Inimigos com nível, que perseguem e atacam, dão XP e soltam itens.
- Spawner que recria os mortos. Projétil. Números de dano.

## Arquivos
- `enemy_data.gd` — Resource do inimigo (atributos, comportamento, XP, loot).
- `enemy.gd` — `Enemy` (CharacterBody2D).
- `enemy_spawner.gd` — mantém N vivos.
- `projectile.gd` — bola de fogo.
- `damage_number.gd` — número que sobe.

## Como funciona
1. O inimigo passeia perto de casa. Se o jogador chega perto (`aggro_radius`), persegue.
2. No alcance: chama `receive_hit(dano, status)` no alvo.
   - Dano = força × `attack_mult`.
3. Nível: `CharacterStats` com `level` (atributos crescem pelo `StatsData`).
4. Ao morrer emite `died`. A cena dá o XP (`xp_for(nível)`), moedas e itens.

## Para mudar
- `data/enemies/*.tres`, `data/loot/*.tres`.
- Spawners: `SPAWNS` em `game/main.gd`.

## Precisa de
- `stats/`, `items/`.
- Camadas: 1 mundo, 2 jogador, 3 inimigos.
