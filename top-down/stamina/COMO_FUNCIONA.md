# Stamina

**O que faz:** energia gasta por ataque, esquiva, bloqueio e habilidades. Volta sozinha, mais rápido parado.

## Arquivos
- `stamina.gd`: componente `Stamina` (nó filho do jogador).

## Como funciona
1. `spend(x)` → gasta se tiver tudo; senão retorna `false` (a ação não sai).
2. `drain(x)` → gasta o que tiver e retorna o que faltou (o bloqueio usa: faltou = guarda quebra).
3. Depois de gastar, espera `regen_delay` e recupera `regen_rate` por segundo.
4. Andando recupera só `moving_regen` (35%). O dono chama `set_resting(parado)`.

## Para mudar
`max_stamina`, `regen_rate`, `moving_regen`, `regen_delay`. Custos ficam no jogador (`attack_stamina`, `dodge_stamina`, `block_stamina`) e em cada `SkillData`.

## Precisa de
Nada. Sinais: `changed(atual, max)`, `exhausted`.
