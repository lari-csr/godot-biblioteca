# Sons

**O que faz:** sons gerados por código, sem arquivos. É autoload (`Sfx`).

## Arquivos
- `sfx.gd`: `Sfx.play("draw")`.

## Sons
`draw`, `play`, `shuffle`, `flip`, `hover`, `select`, `error`, `hit`, `block`, `heal`, `win`, `lose`.

## Como funciona
1. No começo, monta cada som como uma lista de notas (ou ruído).
2. Toca em um de 10 players, em rodízio, com variação pequena de tom.

## Precisa de
Nada. Os componentes **não** chamam `Sfx`: quem chama são as demos.
