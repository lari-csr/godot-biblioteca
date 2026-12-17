# Encaixe

**O que faz:** você arrasta as peças da bandeja até o lugar certo. Perto o bastante, elas encaixam sozinhas.

## Arquivos
- `jigsaw.gd`: regras, desenho e arrastar.
- `levels.txt`: as fases (só opções).

## Como funciona
1. A imagem é gerada e cortada em peças. Cada peça guarda seu lugar (`target`).
2. As peças soltas ficam menores na bandeja e crescem ao serem pegas.
3. Pegar → `_grab()` pega a peça de cima e guarda o estado (para o Ctrl+Z).
4. Soltar → `_drop()`:
   - perto do lugar (menos que `snap` pixels) → `_place()` encaixa;
   - longe → volta a ficar pequena onde caiu.
5. Todas encaixadas → `win()`.

## Controles
- Mouse: arrastar.
- Teclado/controle: as setas movem um ponteiro; Enter pega e solta.

## Opções da fase
- `size: 3 3`: quantas peças.
- `snap: 14`: distância do encaixe (maior = mais fácil).
- `seed: 2`: muda a imagem.

## Para mudar
- Velocidade do ponteiro: `@export pointer_speed`.

## Para copiar
A pasta `jigsaw/` + `common/`.
