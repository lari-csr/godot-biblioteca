# Escada

**O que faz:** uma área onde o jogador sobe e desce.

## Arquivos
- `ladder.gd` + `.tscn`: uma `Area2D` no grupo `ladder`.

## Como funciona
1. A escada só existe como área: **quem sobe é o jogador**.
2. O jogador aperta para cima ou para baixo → procura uma área do grupo `ladder` encostada nele.
3. Achou → centraliza na escada e entra no estado "escada".
4. A área passa 8 px acima do topo, para dar para descer a partir de cima.

## Dica
Ponha uma tábua vazada no topo. Assim dá para ficar em pé em cima da escada.

## Para mudar
- `height`: altura (a origem é o topo).
- `width`, `color`.

## Precisa de
Camada 5 (é o `ladder_layer` do jogador).
