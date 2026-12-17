# Lutador

**O que faz:** vida, escudo e a próxima ação do inimigo, desenhados.

## Arquivos
- `fighter.gd` (`Fighter`).

## Como funciona
1. `take_damage(n)`: o escudo absorve primeiro, o resto tira vida. Pisca e treme.
2. `heal(n)`: até `max_health`. `add_block(n)`: soma escudo.
3. `reset_block()`: chame no começo do turno de quem tem escudo.
4. Sinais: `damaged(dano, bloqueado)`, `healed`, `block_changed`, `died`.
5. `intent`: ícone e número em cima do inimigo (a próxima ação).

## Precisa de
- `card/` (`CardArt`, para os ícones).
