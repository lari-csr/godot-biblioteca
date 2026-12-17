# Furtividade

**O que faz:** cone de visão no chão, barra de suspeita, barulho, esconderijos, pedra para distrair, escuro e ataque pelas costas.

## Arquivos
- `awareness.gd`: componente `Awareness` (filho "Awareness" do inimigo). Cone + barra.
- `noise_event.gd`: `NoiseEvent.make(pai, ponto, raio, força)` avisa quem ouve e mostra um anel.
- `hiding_spot.gd`: moita (`hide_bush.tscn`) e armário (`closet.tscn`).
- `thrown_stone.gd`: pedra jogada em arco; faz barulho onde cai.

## Suspeita
| Estado | Barra | O inimigo |
|---|---|---|
| tranquilo | vazia | patrulha |
| desconfiado (`?`) | passou de `suspicious_at` | vai olhar o ponto suspeito |
| alerta (`!`) | cheia | persegue |

- Vendo o jogador, a barra enche (mais rápido perto). Sem ver, esvazia.
- O cone é cortado por paredes (raios na camada 1).

## O que muda a visão
- **Escuro:** a fase põe `darkness = 1` em sala escura → alcance × `dark_sight_mult`. Perto de tocha, normal.
- **Agachar:** alcance × `crouch_sight_mult`; não faz barulho.
- **Correr:** faz barulho (`NoiseEvent`) a cada `run_noise_interval`.
- **Esconderijo:** `is_hidden()` → não é visto. Moita: basta estar dentro sem correr nem atacar. Armário: E entra e sai.

## Ataque pelas costas
Inimigo com `Awareness`, não alerta, golpe do jogador vindo de trás → morre na hora ("Furtivo!").

## Para mudar
No `Awareness`: `sight_range`, `fov_degrees`, `fill_near`, `fill_far`, `decay`, `show_cone`.

## Precisa de
- Jogador no grupo `player` com `is_hidden()` e `is_crouching()`.
- Tochas no grupo `lights` com filho `Light`.
- Ações `run`, `crouch`, `throw`.
