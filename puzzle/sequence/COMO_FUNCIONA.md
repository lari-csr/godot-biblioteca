# Sequência (estilo Genius)

**O que faz:** mostra uma sequência de cores e sons; você repete. A cada rodada ela ganha um passo e fica mais rápida.

## Arquivos
- `sequence.gd`: regras e botões.
- `sequence_level.gd`: uma fase (cores, notas, rodadas e velocidade). As fases ficam em `levels/`.

## Como funciona
1. `_next_round()` → soma uma cor ao acaso na lista `sequence`.
2. `_play_sequence()` → acende cada botão e toca a nota dele.
3. Sua vez → `_on_activated()` confere cada clique.
4. Errou → conta um erro e mostra a sequência de novo.
5. Fez todas as rodadas → `win()`.

## Velocidade
`_interval()` = `start_interval - speed_up × rodada` (nunca abaixo de `min_interval`).

## Estrelas
Pelos erros: 0 erros = 3★, 1 erro = 2★.

## Para mudar
- Mais botões: adicione itens em `colors` e `notes` na fase.
- Mais difícil: aumente `rounds` ou `speed_up`.

## Para copiar
A pasta `sequence/` + `common/`.
