# Canos

**O que faz:** você gira as peças até a água chegar a todos os canos.

## Arquivos
- `pipes.gd`: regras, desenho, gerador e dica.
- `levels.txt`: as fases (o desenho é a fase **resolvida**).

## Como cada peça é guardada
Um número com as saídas somadas: cima = 1, direita = 2, baixo = 4, esquerda = 8.
Exemplo: `─` = direita + esquerda = 10.

## Como funciona
1. No começo, cada peça é girada ao acaso.
2. Clique → `_turn()` gira 90°. Botão direito ou Q gira para o outro lado.
3. `connected()` → segue a água a partir da fonte e acende os canos ligados.
4. Tudo aceso e sem ponta solta → `win()`.

## Gerador (`random: 6 6`)
- `generate()` cria uma árvore ao acaso ligando todas as células.
- Como nasce resolvido e depois só é girado, **sempre tem solução**.

## Para mudar
- Fase pronta: desenhe com `─ │ ┌ ┐ └ ┘ ├ ┤ ┬ ┴ ┼ ╵ ╶ ╷ ╴` e diga a fonte com `source: x y`.
- Fase aleatória: só `random: largura altura`.

## Para copiar
A pasta `pipes/` + `common/`.
