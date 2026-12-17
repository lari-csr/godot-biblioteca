# Traduções da interface

**O que faz:** textos de botões e telas em português e inglês.

## Arquivos
- `ui.csv`: uma linha por texto (`chave,pt,en`). O Godot gera os `.translation` ao importar.

## Como funciona
1. Botões e Labels com `text = "MENU_QUIT"` se traduzem sozinhos.
2. No código: `tr("MENU_QUIT")`.
3. As falas **não** ficam aqui: ficam nos JSON.
