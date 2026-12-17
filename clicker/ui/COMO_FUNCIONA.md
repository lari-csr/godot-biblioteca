# ui — painéis da interface

## O que faz
- Loja de geradores (×1, ×10, Máx) e de melhorias.
- Abas de conquistas, estatísticas, prestígio e opções.
- Tela "enquanto você estava fora" e lista de bônus ativos.

## Arquivos
- `shop_button.gd` — botão de loja (escurece e mostra "faltam X").
- `generator_panel.gd` — lista de geradores.
- `upgrade_panel.gd` — melhorias liberadas.
- `achievement_panel.gd`, `stats_panel.gd`, `prestige_panel.gd`, `options_panel.gd`.
- `offline_popup.gd` — tela de ganho offline.
- `buff_list.gd` — bônus ativos com barra de tempo.

## Como funciona
1. Cada painel recebe o `economy` (ou `tracker`) e lê dele algumas vezes por segundo.
2. Clicou em comprar: chama o `Economy`. Deu certo → sinal `bought`; não deu → `failed`.
3. A cena ouve esses sinais e toca som, partículas e tremor.

## Para mudar
- Textos e cores: direto nos scripts.
- Quantidade do Máx: `amount_for()` em `generator_panel.gd`.

## Precisa de
- `economy/`, `numbers/`. Conquistas: `achievements/`.
