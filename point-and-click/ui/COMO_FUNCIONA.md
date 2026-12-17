# Interface (texto e diário)

**O que faz:** texto curto na tela e o painel do diário.

## Arquivos
- `say_box.gd` (`SayBox`): `say(texto)` mostra e some sozinho. Tempo cresce com o tamanho do texto.
- `journal_panel.gd` (`JournalPanel`): `open(pistas)` mostra a lista. Clique ou J fecha.

## Para mudar
- Tempo do texto: `min_time` e `time_per_char` no `SayBox`.

## Precisa de
Nada.
