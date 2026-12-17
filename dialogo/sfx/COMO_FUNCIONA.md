# Sons da interface

**O que faz:** sons gerados por código, sem arquivos. É autoload (`Sfx`).

## Sons
`select`, `confirm`, `error`, `right`, `wrong`, `item`, `door`, `tick`, `end`.

## Como funciona
1. `Sfx.play("item")`.
2. O evento `play_sound` do JSON chama isto (nas demos).

## Precisa de
Nada. Os componentes **não** chamam `Sfx`: quem chama são as demos.
