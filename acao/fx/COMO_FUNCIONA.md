# Effects (partículas e números de dano)

**O que faz:** faíscas, anéis de explosão e números de dano, todos num nó só.

## Arquivo
- `effects.gd`: um `Node2D`.

## A ideia
Igual ao `BulletPool`: cada efeito é um dado numa lista, sem nó. Um único `_draw()` desenha tudo.

## Para usar
```gdscript
fx.burst(posição, cor)                 # faíscas para todos os lados
fx.burst(posição, cor, 8, 120, direção) # faíscas num cone
fx.ring(posição, raio, cor)            # anel de explosão
fx.number(posição, 12)                 # número de dano subindo
fx.clear()                             # some com tudo
```

## Para mudar
- `numbers_enabled`, `particles_enabled`: ligam e desligam números e partículas.
- `max_particles`, `max_numbers`: limites na tela.

## Precisa de
Nada.
