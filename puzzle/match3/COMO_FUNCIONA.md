# Combinar 3

**O que faz:** você troca peças vizinhas para formar linhas de 3 ou mais. Elas somem, as de cima caem e entram novas.

## Arquivos
- `match3.gd`: regras, desenho e animações.
- `levels.txt`: as fases (só opções).

## Como funciona
1. `_new_board()` → monta o tabuleiro sem nenhum grupo pronto e com pelo menos 1 jogada.
2. Troca → `_try_swap()`. Não formou grupo → destroca e treme.
3. `_resolve()` repete enquanto houver grupo:
   - `find_matches()` acha as linhas de 3+;
   - as peças somem e os pontos sobem (× combo);
   - `_fall()` faz cair e cria peças novas.
4. Sem jogada possível (`find_move()` vazio) → `_shuffle()` embaralha.
5. Bateu a meta de pontos → `win()`. Acabaram as trocas → `fail()`.

## Controles
- Mouse: clique em uma peça e depois na vizinha, ou arraste.
- Teclado: Enter seleciona, seta troca.

## Opções da fase
- `size: 7 7`: tamanho do tabuleiro.
- `colors: 5`: tipos de peça (menos = mais fácil).
- `moves: 20`: limite de trocas.
- `goal: 1000`: pontos para vencer.

## Para mudar
- Velocidade: `@export swap_time` e `fall_time`.

## Para copiar
A pasta `match3/` + `common/`.
