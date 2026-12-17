# Inventário

**O que faz:** barra de itens embaixo. Selecionar, usar no cenário e combinar.

## Arquivos
- `item_data.gd` (`ItemData`): um item. Ícone feito de polígonos (coordenadas de -1 a 1).
- `recipe_data.gd` (`RecipeData`): item A + item B = resultado.
- `item_icon.gd` (`ItemIcon`): desenha um item (também como silhueta).
- `inventory_bar.gd` (`InventoryBar`): a barra. Sinal `item_clicked(item, right)`.

## Como funciona
1. Clique esquerdo num item → seleciona (aparece no cursor).
2. Com item selecionado, clique num objeto → usa (`item_uses` do objeto).
3. Com item selecionado, clique em outro item → combina (procura em `recipes` do `Adventure`).
4. Clique direito num item → olha (`on_look` ou `description`).
5. Item ganho voa até a barra em arco; a barra só mostra quando ele chega.

## Para mudar
- Item novo: crie um `.tres` de `ItemData`. Ícone: polígonos ou `icon_texture`.
- Combinação nova: adicione um `RecipeData` em `recipes` do `Adventure`.

## Precisa de
Nada.
