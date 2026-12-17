# Pit (buraco)

**O que faz:** quem pisa no buraco cai.

## Arquivos
- `pit.gd` + `.tscn`: `Area2D` + `NavigationObstacle2D`.

## Como funciona
1. A cada frame, olha quem está em cima.
2. Tem `fall_into_pit()`? → chama.
3. Cada um cai do seu jeito:
   - **jogador:** encolhe, volta ao início da sala e perde 1 coração;
   - **inimigo:** encolhe e some.
4. Durante a esquiva, o jogador passa por cima.

## Detalhes
- A área é um pouco menor que o desenho (`edge_margin`): só cai quem passa da borda.
- O `NavigationObstacle2D` tira o buraco do mapa de navegação, para os inimigos não andarem por cima.
  Para isso, o buraco precisa estar no grupo `nav_source`.

## Para mudar
- `size_tiles`: tamanho do buraco.

## Precisa de
Máscara 2 (jogador) e 3 (inimigo).
