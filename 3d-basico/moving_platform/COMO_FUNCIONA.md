# Plataforma móvel

**O que faz:** vai e volta entre a posição inicial e `offset`. Quem está em cima vai junto.

## Como funciona
- É um `AnimatableBody3D` com `sync_to_physics`, movido por um tween em loop (modo física).
- O `CharacterBody3D` em cima herda a velocidade do chão sozinho, no `move_and_slide`. Não precisa de código no jogador.
- Caixas (`RigidBody3D`) também vão junto, pelo atrito.

## Para mudar
- `offset`: vertical vira elevador.
- `duration`, `wait`, `start_delay`.
- `active` (pausa).

## Precisa de
Nada.
