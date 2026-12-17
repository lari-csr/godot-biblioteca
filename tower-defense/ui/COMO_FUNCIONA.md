# ui — interface

## O que faz
- Barra de cima: vidas, dinheiro, onda, botão da próxima onda (com bônus), pausa e velocidade.
- Lado direito:
  - prévia da próxima onda;
  - menu de construir;
  - painel da torre selecionada.
- Tela de fim com estrelas.

## Arquivos
- `ui_kit.gd` — cores e estilos.
- `icon_view.gd` — desenha um inimigo ou uma torre como ícone.
- `hud.gd` — barra de cima.
- `wave_preview.gd` — próxima onda.
- `build_menu.gd` — botões das torres.
- `tower_panel.gd` — números da torre, alvo, melhorar, vender.
- `end_screen.gd` — vitória ou derrota.

## Como funciona
1. Tudo feito em código.
2. Os botões só avisam por sinais. Quem usa (`game/main.gd`) decide o que fazer.
3. Para atualizar, chame os `set_*`, `show_*` e `refresh`.

## Para mudar
- Cores: `ui_kit.gd`.

## Precisa de
- `towers/`, `enemies/`, `waves/` (para mostrar os dados).
