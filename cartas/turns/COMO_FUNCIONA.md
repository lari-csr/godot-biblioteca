# Turnos e energia

**O que faz:** fases do turno e a energia que as cartas gastam.

## Arquivos
- `turn_manager.gd` (`TurnManager`): lados (`Team`) e fases (`Phase`).
- `energy.gd` (`Energy`): energia, com o contador desenhado.

## Como funciona
1. `start()` começa: COMPRAR → JOGAR → FIM, e passa para o outro lado.
2. A cada fase sai `phase_changed(lado, fase)`. **Quem ouve** faz o trabalho e chama `next_phase()`.
3. `end_turn()`: só funciona na fase JOGAR (botão "Fim do turno").
4. `Energy.refill()` no começo do turno. `spend(n)` falha se não tem o bastante.

## Precisa de
Nada.
