# Pickups (moedas e power-ups)

**O que faz:** itens no chão; as moedas são puxadas quando o jogador chega perto.

## Arquivos
- `pickup_data.gd`: os dados do item (`PickupData`).
- `pickup.gd` + `.tscn`: o item no chão.
- `coin.tres`, `heal.tres`, `speed.tres`, `triple.tres`.

## Como funciona
1. Nasce dando um pulinho numa direção ao acaso.
2. Sem física: a cada frame, só mede a distância até o jogador.
3. Com `magnet` e jogador mais perto que `magnet_radius` → voa até ele.
4. Chegou bem perto (`collect_radius`) → chama `collect(data)` no jogador e some.
5. Passou `lifetime` → some. Pisca nos últimos 2 segundos.

## Tipos (`Kind`)
| Tipo | Efeito no jogador |
|---|---|
| COIN | soma moedas |
| HEAL | cura |
| SPEED | corre mais por `duration` segundos |
| TRIPLE | tiro triplo por `duration` segundos |

## Item novo
Duplique um `.tres` e mude os valores.

## Precisa de
Quem pega precisa ter `collect(data)` e a variável `magnet_radius`.
