# Door (porta)

**O que faz:** uma porta que abre e fecha. Pode precisar de chave.

## Arquivos
- `door.gd` + `.tscn`: `StaticBody2D` + `Interactable` + `LightOccluder2D` (faz sombra).

## Dois jeitos de abrir
1. **Por botão:** ligue o sinal do botão de chão em `set_open(bool)`.
2. **Por chave:** com `needs_key`, o jogador interage → a porta chama `use_key()` nele.
   - Ele tinha chave → abre e deixa de ser trancada (depois abre e fecha como porta comum).
   - Não tinha → mostra "Precisa de chave".

## Como funciona
- `is_open` liga e desliga a colisão, a sombra e o desenho.
- `size_tiles` muda o tamanho de tudo junto (colisão, desenho e sombra).
- Tem `@tool`: dá para ver o resultado no editor.

## Precisa de
A pasta `interactable/`. Camada 1.
