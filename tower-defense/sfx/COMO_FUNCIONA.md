# sfx — sons

## O que faz
- Sons gerados por código (sem arquivos): construir, melhorar, vender, tiros, explosão, base, onda, vitória, derrota.

## Arquivos
- `sfx.gd` — autoload `Sfx`. Uso: `Sfx.play("build")`.

## Como funciona
1. Cria as ondas sonoras (quadrada, triângulo, seno, ruído) ao abrir o jogo.
2. Toca num de 12 players, em rodízio.
3. O mesmo som não toca duas vezes em menos de `min_gap_ms` (muitas torres atirando juntas).

## Para mudar
- Volume: `volume_db`. Sons: `_ready()`.

## Precisa de
- Autoload `Sfx`. Só `game/main.gd` chama; os componentes não dependem dele.
