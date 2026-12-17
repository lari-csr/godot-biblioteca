# Inimigo

**O que faz:** patrulha, vê o jogador, persegue desviando das paredes, desiste e volta. A versão atirador mira e atira. Pode fugir, ser atordoado, sofrer efeitos e (com `Awareness`) ser furtivo.

## Arquivos
- `enemy.gd`: um script para os dois inimigos.
- `enemy.tscn`: o inimigo de perto.
- `shooter.tscn`: o atirador (mesmo script, com `can_shoot = true`).
- `guard.tscn`: guarda com `Awareness` (cone de visão, suspeita, ataque pelas costas).
- `coward.tscn`: foge com pouca vida (`flee_below = 1`).
- `poison.tscn`: o toque envenena (`Hitbox.effect`).

## Estados
| Estado | O que faz |
|---|---|
| patrulha | anda pelos `patrol_points` e espera em cada um |
| persegue | vai até onde viu o jogador por último |
| volta | desistiu e volta para casa |
| mira | o atirador para, treme e atira |
| dano | é empurrado e depois passa a perseguir |
| investiga | (com `Awareness`) vai até o barulho/ponto suspeito e olha em volta |
| foge | vida ≤ `flee_below`: corre para o lado mais livre, longe do jogador |
| atordoado | parry do jogador: parado por um tempo, não machuca |

## Como ele vê (`_can_see_target()`)
1. O jogador está dentro do `territory` (a sala)?
2. Está mais perto que `sight_range`?
3. Um raio até o jogador não bate em parede (camada 1)?
4. Tudo sim → viu. Mostra "!" e persegue.

## Como desiste
- Ficou `give_up_time` segundos sem ver o jogador, ou
- se afastou mais que `max_chase_distance` de casa.
- Então mostra "?" e volta.

## Como anda
- `_walk_to()` usa o `NavigationAgent2D`, que acha um caminho desviando de paredes e buracos.

## Atirador
- Perto demais (`keep_distance`) → foge.
- No alcance → para e atira.

## Morte
Solta pedacinhos (`Puff`), sorteia um item (`LootDrop`) e emite `died`.

## Precisa de
- Pastas `health/`, `hitbox/`, `hit_flash/`, `loot/`, `pickup/`, `fx/`, `projectile/`, `status_effects/` (o guarda também `stealth/`).
- Um `NavigationRegion2D` na fase.
- O jogador no grupo `player`.
- Camada 3; colide com 1 e 4.
