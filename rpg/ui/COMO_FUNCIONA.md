# ui — interface

## O que faz
- Espaços de item com arrastar e soltar, e dica que compara com o equipado.
- Janelas: ficha + mochila, baú, loja, forja, habilidades, diário e conversa.
- HUD: barras, status, relógio, missões, atalhos e mensagens.

## Arquivos
- `slot_view.gd` — um espaço (inventário ou equipamento).
  - Arrastar move a pilha; Shift, metade; Ctrl, 1.
- `item_mover.gd` — regras do arrastar.
- `item_tooltip.gd` — dica com comparação (verde melhor, vermelho pior).
- `inventory_grid.gd` — grade de um `Inventory`.
- `game_window.gd` — janela base. As outras herdam dela.
- `character_window.gd`, `chest_window.gd`, `shop_window.gd`, `craft_window.gd`,
  `skill_window.gd`, `journal_window.gd`, `talk_window.gd`.
- `skill_slot_view.gd`, `status_icons.gd`, `hud.gd`, `ui_kit.gd` (estilos).

## Como funciona
1. Cada janela recebe os componentes em `setup()` e se atualiza pelos sinais deles.
2. Clique direito num espaço emite `activated`. A cena decide: usar, equipar ou vender.
3. Com uma janela aberta, o jogo pausa (a UI roda com `PROCESS_MODE_ALWAYS`).

## Precisa de
- `items/`, `inventory/`, `stats/`. Cada janela usa os sistemas dela.
