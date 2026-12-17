# Cursor

**O que faz:** cursor desenhado que muda conforme o que está embaixo.

## Arquivos
- `adventure_cursor.gd` (`AdventureCursor`).

## Como funciona
1. Esconde o cursor do sistema e segue o mouse.
2. `mode` escolhe o desenho: apontar, olhar (olho), pegar (mão), usar (engrenagem), falar (balão), sair (seta), esperar.
3. `mode_for(verb)` traduz o `verb` do objeto no modo.
4. `label`: nome do objeto ao lado (vira para a esquerda perto da borda).
5. `item`: item selecionado desenhado junto.
6. Ao sair da cena, devolve o cursor do sistema.

## Precisa de
- `hotspot/` (`ObjectData.Verb`), `inventory/` (`ItemIcon`).
