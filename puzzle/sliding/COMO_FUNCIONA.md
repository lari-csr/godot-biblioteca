# Deslizar (quebra-cabeça de 15)

**O que faz:** você desliza as peças até ordenar os números ou a imagem.

## Arquivos
- `sliding.gd`: regras, desenho e dica.
- `levels.txt`: as fases (só opções, sem desenho).

## Como funciona
1. O tabuleiro é uma lista de números; `0` é o buraco.
2. Embaralhar (`_shuffle()`): move o buraco ao acaso, como se o jogador jogasse.
   Por isso **sempre tem solução**.
3. Clique numa peça na linha ou coluna do buraco → `_move_line()` empurra a fila toda.
4. Seta → move a peça vizinha do buraco.
5. Tudo em ordem → `win()`.

## Dica
- 3x3: busca o caminho mais curto (A*) e marca a peça a mover.
- 4x4: escolhe a jogada que mais aproxima as peças do lugar.

## Opções da fase
- `size: 3`: lado da grade.
- `image: sim`: usa imagem em vez de números.
- `shuffle: 60`: quanto embaralhar.
- `seed: 2`: muda a imagem.

## Para mudar
- Velocidade: `@export slide_time`.

## Para copiar
A pasta `sliding/` + `common/`.
