# Itens (PowerItemData + PowerItem)

**O que faz:** itens que caem dos inimigos.

## PowerItemData (Resource)
- Tipos: `POWER` (nível do tiro), `WEAPON` (arma), `BOMB`, `WINGMAN` (ajudante), `LIFE`, `POINTS`.
- `letter` e `color`: o desenho. `points`: o que vale se não servir.
- `weapons` + `cycle_time` (só `WEAPON`): o item troca de arma enquanto cai. Vale a que estiver aparecendo.

## PowerItem (nó)
1. Sobe um pouco e cai devagar (`fall_speed`).
2. Encostou na nave (`pickup_radius`) → chama `collect(dados, arma)` nela e emite `collected`.
3. Saiu por baixo → some.

## Na demo
- O inimigo "solta item" larga `power.tres`.
- O roteiro troca o item do último da formação (`StageEvent.drop`): arma, ajudante, bomba.

## Precisa de
`weapons/`. Quem coleta tem `can_collect()` e `collect(item, arma)`.
