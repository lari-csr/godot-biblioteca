# Áreas clicáveis (hotspots) e ações

**O que faz:** área de formato livre que responde ao clique. O que acontece vem de um Resource.

## Arquivos
- `hotspot.gd` (`Hotspot`): a área. É um `Polygon2D`: desenhe com a ferramenta de polígono.
- `object_data.gd` (`ObjectData`): nome, descrição, cursor (`verb`) e as ações.
- `action_data.gd` (`ActionData`): uma ação (texto, variáveis, item, close, troca de sala, fim).
- `item_use_data.gd` (`ItemUseData`): "este item, aqui, faz esta ação".

## Como funciona
1. No jogo a área é invisível. O desenho do objeto fica nos **filhos** do hotspot.
2. Mouse em cima → contorno (`hovered`) e nome perto do cursor.
3. Clique direito → `on_look`. Clique esquerdo → `on_interact`. Item selecionado → `item_uses`.
4. Cada lista pode ter várias ações com condição (`if_flags` / `unless_flags`). Vale a **primeira** que passa.
5. Item que não está em `item_uses` → `wrong_item_text` ("Isso não serve aqui.").
6. `show_if` / `hide_if`: some ou aparece conforme uma variável (ex.: `hide_if = "pegou_chave"`).

## Para mudar
- Objeto novo: adicione um `Hotspot`, desenhe o polígono, crie um `ObjectData` no Inspector.
- `walk_point`: onde o boneco para (zero = embaixo da área).
- `walk_to = false`: age sem andar até lá.

## Precisa de
- `inventory/` (`ItemData`).
