# Luzes

**O que faz:** clicar inverte a peça e as 4 vizinhas. O objetivo é apagar todas.

## Arquivos
- `lights.gd`: regras, desenho e solucionador.
- `levels.txt`: as fases (`#` acesa, `.` apagada).

## Como funciona
1. O estado é uma lista de 0 e 1 (`state`).
2. Clicar → `_press()` troca 0↔1 na peça e nas vizinhas.
3. Sem nenhum 1 → `win()`.

## Solucionador (`solve()`)
- Cada clique é uma equação "liga/desliga" (soma em que 1+1 = 0).
- Resolve como um sistema de equações (eliminação de Gauss).
- Se houver mais de uma resposta, escolhe a com menos cliques.
- Ele é usado para:
  - dar a dica (marca uma peça da solução);
  - calcular as estrelas (mínimo de cliques).

## Para mudar
- Nova fase: desenhe em `levels.txt`. Nem toda fase tem solução; para garantir, comece com tudo apagado e "clique" algumas peças no papel.
- Tamanho: o desenho pode ter qualquer largura e altura.

## Para copiar
A pasta `lights/` + `common/`.
