# Sala (cenário e close)

**O que faz:** junta o desenho, os hotspots, o chão e as entradas de um cenário.

## Arquivos
- `room.gd` (`Room`): a sala. Com `closeup = true` vira um close (gaveta, bilhete).
- `flag_toggle.gd` (`FlagToggle`): mostra os filhos só quando uma variável está ligada (ou desligada).

## Como funciona
1. O `Adventure` carrega a sala e chama `refresh(flags)`.
2. `refresh` mostra ou esconde hotspots e `FlagToggle`. Por isso a sala **lembra** o que mudou.
3. `hotspot_at(ponto)`: o hotspot embaixo do mouse. O de baixo na árvore ganha.
4. Entradas: `Marker2D` dentro de um nó `Entries`. A ação de saída diz por qual entrar.
5. Close: aparece por cima, sem personagem, com botão "Voltar (Esc)".
6. Close com script próprio (ex.: cadeado) sobrescreve `handle_click` e emite `action_requested`.

## Montar uma sala
- Nó `Room` → desenho (`Polygon2D`) → `WalkArea` (+ `WalkObstacle`) → `Hotspot`s → `Entries` com `Marker2D`.
- Ligue a `WalkArea` no campo `walk_area`.

## Precisa de
- `hotspot/`, `walk/`.
