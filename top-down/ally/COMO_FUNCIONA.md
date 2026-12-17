# Aliado

**O que faz:** segue o jogador, ataca o inimigo mais perto e acha o caminho sozinho.

## Arquivos
- `ally.gd` + `ally.tscn`.

## Estados
| Estado | O que faz |
|---|---|
| esperando | parado até o jogador chegar perto (recruta) |
| segue | anda atrás do jogador com `NavigationAgent2D` |
| luta | vai até o inimigo mais perto que dá para ver |
| ataca | liga a espada (`Sword`) |
| caído | levou dano demais; levanta depois de `down_time` |

## Não fica preso (sem teletransporte)
1. A cada 0,25 s mede se andou. Quer andar e não saiu do lugar por `stuck_time` → desvia:
   - desliza pela parede por `unstick_time` (alterna o lado a cada tentativa);
   - depois refaz o caminho dali.
2. Lutando: `max_unsticks` desvios seguidos, ou o caminho não chega no inimigo → ignora ele por `give_up_time`.
3. Seguindo: jogador sem caminho → espera no ponto mais perto.
4. Longe (`catch_up_distance`) → anda `catch_up_mult` vezes mais rápido.
5. Troca de sala: a fase chama `enter_room_with_player()`. Até `room_follow_distance` do jogador, entra junto; longe, vem andando.

## Para mudar
`starts_recruited`, `speed`, `follow_distance`, `aggro_range`, `attack_cooldown`, `down_time`; grupo "Caminho" para o desvio.

## Precisa de
- Camada 8 "aliado" (máscara 1 e 4). Hurtbox na máscara 6, espada na camada 5.
- Inimigos no grupo `enemies`, jogador no grupo `player`, `NavigationRegion2D` na fase.
