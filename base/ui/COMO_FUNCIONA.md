# Telas (ui/)

Cada tela fica na sua própria pasta, com cena e script.

## Menu inicial (`main_menu/`)
**O que faz:** botões Novo jogo, Continuar, Como jogar, Opções, Créditos e Sair.
- Novo jogo → `Save.load_requested = false` e abre a fase.
- Continuar → `Save.load_requested = true` (a fase carrega o save). Fica desativado sem save.
- Sair → abre a caixa "Tem certeza?". Na versão web, o botão some.
- **Para mudar:** `@export game_scene` (qual fase abrir) e `music`.

## Opções (`options/`)
**O que faz:** volumes da música e dos efeitos, e tela cheia.
- Abra com `open()`. Ao voltar (botão ou Esc), emite `closed`.
- Cada mudança chama o `Settings`, que salva na hora.
- É usada no menu inicial e na pausa.

## Pausa (`pause/`)
**O que faz:** Continuar, Salvar, Carregar, Opções e Menu principal.
- A ação `pause` abre e fecha.
- Salvar e Carregar só emitem `save_requested` e `load_requested`: **quem salva é a fase**, porque só ela sabe o que guardar.
- `enabled = false` desliga a pausa (no fim da partida).

## Tela de fim (`end_screen/`)
**O que faz:** "Jogar de novo" e "Menu principal".
- `open("Pontos: 10")`: pausa o jogo e mostra o texto.
- Use duas cópias, uma para game over e outra para vitória (mude `title` e `sound`).

## Caixa "Tem certeza?" (`confirm_dialog/`)
- `open("Sair do jogo?")`: responde com os sinais `confirmed` ou `canceled`.
- O foco começa em "Não", e Esc também responde "Não".

## Créditos e Como jogar (`info_screen/`)
- Uma tela de texto com o botão Voltar. Esc também volta.

## Tema (`theme/`)
- `theme.tres` + PNGs dos botões (normal, hover, pressionado, desativado e foco).
- Vale para o projeto todo. Troque os PNGs mantendo os nomes.

## Teclado e controle
- Todas as telas dão foco a um botão ao abrir (`grab_focus()`).
- Assim, as setas e o D-pad funcionam sem mouse.
