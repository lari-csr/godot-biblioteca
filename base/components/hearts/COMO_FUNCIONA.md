# Hearts (vida em corações)

**O que faz:** mostra a vida como corações cheios e vazios.

## Arquivos
- `hearts.gd`: um `HBoxContainer` com o script.
- `heart_full.png`, `heart_empty.png`: as imagens (pode trocar).

## Como funciona
1. `max_value` → cria um `TextureRect` por coração.
2. `value` → os primeiros ficam cheios, o resto vazios.
3. Perdeu vida → o coração que esvaziou dá um pulo.
4. Tem `@tool`: dá para ver o resultado direto no editor.

## Para usar
```gdscript
$Hearts.max_value = 3
$Hearts.value = 2
```

## Por que imagens e não o caractere ♥?
A fonte padrão da versão web não tem o ♥.

## Para mudar
- `full_texture`, `empty_texture`: outras imagens.
- `heart_size`: tamanho de cada coração.

## Precisa de
Nada.
