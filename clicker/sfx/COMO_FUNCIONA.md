# sfx — sons

## O que faz
- Sons gerados por código (sem arquivos de áudio).

## Arquivos
- `sfx.gd` — autoload `Sfx`.

## Como funciona
1. No início, cria cada som como uma onda (quadrada, triângulo ou seno).
2. `Sfx.play("click", 1.05)`: toca com o tom (pitch) pedido.
3. Usa 8 players em rodízio para sons ao mesmo tempo.

## Para mudar
- Notas de cada som: em `_ready()`.
- `volume_db`, `enabled`.

## Precisa de
- Autoload `Sfx` no Project Settings. Os componentes não usam; só a cena do jogo.
