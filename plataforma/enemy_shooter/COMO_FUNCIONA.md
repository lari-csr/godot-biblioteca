# Inimigo que atira

**O que faz:** fica parado, vira para o jogador e atira quando o vê. Pisca antes de cada tiro. Pular em cima derrota.

## Como funciona
1. **Vê o alvo** se valerem as três condições:
   - está a até `sight_range` na horizontal e `max_height_diff` na vertical;
   - um raio do topo do corpo até o jogador não bate no mundo (camada 1);
   - o jogador não está morto (`is_dead()`).
2. **Contagem:**
   - vendo o alvo, `_timer` desce;
   - abaixo de `windup`, pisca branco (aviso);
   - chegou a zero: atira e recomeça em `fire_interval`.
3. **Sem ver:** o timer volta para pelo menos `windup + 0,2 s`. Ao aparecer, o jogador sempre vê o aviso.
4. **Mira:**
   - `aim_at_target` desligado: atira reto para o lado;
   - ligado: mira no jogador.
5. **Pisão:**
   - vale se o jogador cai e os pés vinham de cima de `stomp_height`;
   - usa a posição de 2 quadros antes, porque o sinal da área chega depois do contato;
   - de lado → `die()`.
- Sinais `fired(projétil)` e `defeated`.

## Precisa de
- `projectile/`;
- `target` (o jogador, com `bounce()`, `die()` e `is_dead()`);
- camada 4; máscara 1 + 3.
