# Projétil

**O que faz:** tiro reto, usado pelo atirador e pelo chefe.

## Como funciona
- `Area2D` que anda `direction × speed` por quadro de física.
- Máscara 1 (mundo) e 2 (jogador):
  - bateu em quem tem `die()` → chama `die()`;
  - bateu em qualquer coisa → some.
- Some sozinho depois de `lifetime`.
- O desenho é feito em `_draw` (círculo); `radius` e `color` mudam o visual (não a colisão).
- Sinal `hit(body)`.

## Precisa de
Jogador na camada 2, com `die()`.
