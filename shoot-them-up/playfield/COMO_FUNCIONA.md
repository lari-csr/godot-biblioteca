# Playfield (direção da rolagem)

**O que faz:** é a área de jogo. Escolhe a rolagem vertical ou horizontal pelo `direction`.

## A ideia
Todo o jogo é escrito como se fosse **vertical**: x vai de um lado ao outro, y vai da frente (0) para trás. A "frente" é para cima.
- **Vertical:** o nó fica parado, no meio da tela (sobram faixas dos lados para o HUD).
- **Horizontal:** o nó gira +90°. O "para cima" do jogo vira a direita da tela.

Assim, caminhos, padrões de tiro e o roteiro servem para as duas direções sem mudar nada.

## Como funciona
1. `apply_layout()` escolhe o tamanho (`vertical_size` ou `horizontal_size`), a rotação e a posição.
2. Emite `layout_changed` (a fase ajusta os limites da nave, dos tiros e do fundo).
3. Desenha a cor de fundo (`background`).

## Para usar
- Ponha tudo do jogo como filho dele e use `position` (coordenadas do jogo).
- Controle lido da tela → direção no jogo: `input.rotated(-global_rotation)` (a nave já faz isso).
- `rect()`: área no jogo. `screen_rect()`: área na tela (para o HUD).
- Texto dentro dele: desfaça a rotação com `draw_set_transform(pos, -global_rotation)`.

## Precisa de
Nada.
