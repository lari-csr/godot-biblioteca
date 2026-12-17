# data — os dados do jogo

## O que faz
- Todos os geradores, melhorias, conquistas e bônus, em `.tres`.

## Arquivos
- `config.tres` — listas + números de equilíbrio (abra no Inspector).
- `generators/`, `upgrades/`, `achievements/`, `bonuses/`.

## Como funciona
1. O `Economy` lê o `config.tres`.
2. O `AchievementTracker` e o `BonusSpawner` têm suas listas no `main.tscn`.

## Para mudar
- Edite os `.tres` no Inspector.
- Cuidado: `tools/build_data.gd` **apaga e recria** tudo isto.

## Precisa de
- `economy/`, `achievements/`, `events/`.
