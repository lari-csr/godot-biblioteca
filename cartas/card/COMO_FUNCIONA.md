# Carta

**O que faz:** os dados de uma carta (Resource) e a cena que mostra ela.

## Arquivos
- `card_data.gd` (`CardData`): nome, custo, tipo, alvo, arte, descrição, efeitos, removida, atributos.
- `card_view.gd` + `card_view.tscn` (`CardView`): a carta na tela. Origem no centro.
- `card_art.gd` (`CardArt`): desenha o ícone da arte com formas (quando não há imagem).
- `fit_label.gd` (`FitLabel`): Label que diminui a fonte até o texto caber.
- `card_library.gd` (`CardLibrary`): lista de todas as cartas.

## Como funciona
1. `CardView` desliza até `target_position`, `target_rotation` e `target_scale` (quem define é a mão).
2. `flip()`: encolhe na horizontal, troca o lado, volta. Verso desenhado em `_draw_back`.
3. `playable = false` → escurece. `glow = true` → brilho pulsando em volta.
4. Arrastando (`dragging`) → inclina conforme a velocidade do movimento.
5. Texto vazio em `description` → monta com o `describe()` de cada efeito.
6. `stats` preenchido → mostra os atributos no lugar do texto (demo de comparar).

## Carta nova (sem código)
Duplique um `.tres` de `data/cards/`, mude os campos e adicione efeitos no Inspector.

## Precisa de
- `effects/` (`EffectData`).
