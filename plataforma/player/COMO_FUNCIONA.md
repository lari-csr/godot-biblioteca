# Jogador de plataforma

**O que faz:** anda, pula, pula duas vezes, desliza e pula na parede, dá dash, sobe escada e desce de plataforma vazada.

## Arquivos
- `player.gd`: tudo do jogador.
- `player.tscn`: corpo, rosto, partículas e o texto do estado.

## Máquina de estados
Uma variável `state` diz o que o jogador está fazendo agora:

| Estado | Função que roda |
|---|---|
| parado / correndo | `_state_ground()` |
| pulando / caindo | `_state_air()` |
| na parede | `_state_wall()` |
| dash | `_state_dash()` |
| escada | `_state_climb()` |

A cada frame:
1. `_read_input()`: lê as teclas e desconta os timers.
2. A função do estado atual decide a velocidade.
3. `move_and_slide()`: move.
4. `_check_transitions()`: troca de estado se precisar (ex.: saiu do chão → caindo).

## Pulo
- Você define **altura** (`jump_height`) e **tempo até o topo** (`time_to_peak`). O código calcula a gravidade e a velocidade.
- **Coyote time:** ainda pula logo depois de sair da beirada.
- **Jump buffer:** apertar um pouco antes de tocar o chão também vale.
- **Pulo variável:** soltar o botão cedo corta a subida (`jump_cut`).
- **Queda pesada:** gravidade maior na descida (`time_to_land`).

## Outras habilidades
- **Parede:** encostado e caindo → desliza devagar. Pular → empurra para longe da parede.
- **Dash:** velocidade fixa por `dash_time`, em 8 direções. Recarrega ao tocar o chão.
- **Escada:** procura uma `Area2D` do grupo `ladder` encostada (`_find_ladder()`).
- **Plataforma vazada:** apertar para baixo desliga a camada 3 da máscara por `drop_time`.

## Sensação
- Estica no pulo e achata ao cair (`squash_stretch`).
- Solta poeira ao pousar e deixa um rastro no dash.
- O corpo escurece quando o dash está gasto.

## Para usar com outros objetos
- `bounce(força)`: joga para cima (molas, pisar em inimigo).
- `die()` / `respawn(posição)`.
- Sinais: `jumped`, `landed`, `died`, `state_changed`.

## Para mudar
Cada habilidade liga e desliga no Inspetor, separada em grupos (Andar, Pulo, Queda, Parede, Dash...).

## Precisa de
- Ações `move_left`, `move_right`, `move_up`, `move_down`, `jump`, `dash`.
- Camada 2. Máscara 1 (mundo) + 3 (vazada).
