# Crate (caixa de empurrar)

**O que faz:** uma caixa que anda 1 tile cada vez que é empurrada.

## Arquivos
- `crate.gd` + `.tscn`: um `CharacterBody2D`.

## Como funciona
1. O jogador chama `push(direção)`.
2. `test_move()` → tem algo no caminho? Então não anda e devolve `false`.
3. Livre → desliza 1 tile com Tween e emite `moved`.
4. Enquanto anda, ignora novos empurrões.

## Quem decide empurrar?
O jogador: ele precisa ficar andando contra a caixa por `push_delay` segundos.

## Para mudar
- `tile_size`: tamanho do passo.
- `move_time`: tempo do passo.

## Precisa de
Camada 4. Colide com 1, 3 e 4.
