# Fase de teste (level/)

**O que faz:** uma fase com 13 áreas, uma por mecânica. Cada área mostra o nome e a explicação na tela.

## Arquivos
- `test_level.tscn`: a fase (gerada por `tools/build_level.gd`).
- `level.gd`: liga tudo.
- `hud.gd`: contador de moedas e lista de habilidades.

## O que `level.gd` faz
1. Acha moedas e checkpoints pelos **grupos** (`coin`, `checkpoint`) e liga os sinais.
2. Moeda pega → soma e atualiza o HUD.
3. Checkpoint → guarda o ponto de renascer.
4. Jogador morreu → espera `respawn_delay` e chama `respawn()`.
5. Caiu abaixo da fase (`fall_margin`) → `die()`.

## Atalhos de teste
- Teclas **1 a 0**: ligam e desligam habilidades do jogador (lista `TOGGLES`).
- **R**: volta ao checkpoint.

## Atenção
Se você editar a fase no editor, **não rode** `tools/build_level.gd` de novo: ele sobrescreve a cena.

## Precisa de
Todas as outras pastas.
