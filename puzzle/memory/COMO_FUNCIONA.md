# Memória

**O que faz:** vira duas cartas por vez; quando forem iguais, ficam abertas.

## Arquivos
- `memory.gd`: regras, desenho e animação das cartas.
- `card_data.gd`: uma carta (forma e cor). As cartas ficam em `cards/`.
- `memory_level.gd`: uma fase (tamanho da grade e cartas usadas). As fases ficam em `levels/`.

## Como funciona
1. Clicar → `_on_activated()` vira a carta com `_flip()`, que encolhe e estica no eixo X.
2. Com 2 cartas abertas → `_check_pair()` compara as duas.
3. São iguais → ficam abertas. Não são → tremem e desviram.
4. Todos os pares achados → `win()`.

## Para mudar
- Tamanho da grade: abra `levels/2.tres` e mude `columns` e `rows`.
- Carta nova: duplique um `.tres` de `cards/` e mude a cor e os lados.
- Espiar no começo: `peek_time` na fase.
- Velocidade: `@export flip_time` e `miss_delay`.

## Para copiar
A pasta `memory/` + `common/`.
