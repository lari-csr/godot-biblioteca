# Histórico

**O que faz:** lista das falas já lidas e das escolhas feitas.

## Arquivos
- `history_panel.gd` (`HistoryPanel`).

## Como funciona
1. O runner guarda cada fala em `state.history`.
2. `open(state.history)` ou `toggle(...)` mostra. H, Esc ou "Fechar" fecha.

## Precisa de
- Input Map: `history`, `cancel`.
