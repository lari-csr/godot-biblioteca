# Inimigo

**O que faz:** patrulha pontos, vê o jogador, persegue com `NavigationAgent3D`, ataca de perto, pula nos links e desvia dos outros.

## Estados (enum + `match`)
| Estado | O que faz | Sai quando |
|---|---|---|
| PATROL | anda até o próximo ponto e espera `patrol_wait` | vê o alvo → CHASE |
| CHASE | refaz o caminho a cada 0,2 s | perto → ATTACK; sem ver por `lose_time` → PATROL |
| ATTACK | para, vira, espera `windup` e liga a Hitbox | acaba → CHASE |
| HURT | empurrão, parado `hurt_time` | → CHASE (mesmo sem ver) |
| DEAD | achata e some | — |
| JUMP | no ar, mantém o impulso | toca o chão → volta ao estado de antes |

## Visão
Vê o alvo se as três condições valerem:
1. está a até `sight_range`;
2. está dentro de `sight_angle_deg` da frente, ou a menos de `notice_range`;
3. um raio dos olhos até o alvo não bate na camada 1.

## Navegação
- A fase tem um `NavigationRegion3D` com a malha assada pelo gerador.
- O agente dá `get_next_path_position()`; o inimigo anda reto até esse ponto.
- `path_height_offset = 0,5`: a malha fica 0,5 m acima do chão; sem isso ele trava num ponto.

## Pulo (`NavigationLink3D`)
1. O caminho passa por um link → sinal `link_reached` → `jump_to(saída)`.
2. Reforço: próximo ponto mais alto que `jump_min_rise` e a menos de `jump_reach` → pula.
3. `jump_to`: sobe até `jump_extra_height` acima do ponto mais alto; calcula a velocidade para cair na saída.
4. Só um pulo por vez (o link e o reforço podem pedir no mesmo frame).

## Desvio (avoidance)
- `use_avoidance`: o agente recebe a velocidade desejada e devolve uma segura em `velocity_computed`.
- Usa a segura do frame anterior.
- Travou de frente com outro (segura < metade da desejada) → pede `keep_right_angle` para a direita. Os dois desviam, cada um para o seu lado.

## Save
- `save_state()`: morto, posição, vida. `load_state()`: morto → some.

## Precisa de
- `combat/`;
- um `NavigationRegion3D` na fase;
- `target` (o jogador) e `patrol_points` (`Marker3D`).
