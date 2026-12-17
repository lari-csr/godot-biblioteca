# Espinhos

**O que faz:** mata quem encosta.

## Arquivos
- `spikes.gd` + `.tscn`: uma `Area2D`.

## Como funciona
1. Alguém encosta → emite `touched`.
2. Tem o método `die`? → chama `die()`.
3. A fase ouve o `died` do jogador e faz ele renascer no último checkpoint.

## Para mudar
- `width`: largura da fileira (desenha quantos espinhos couberem).
- `spike_width`, `spike_height`, `color`.
- Tem `@tool`: o resultado aparece no editor.

## Precisa de
O jogador na camada 2. A origem é o canto inferior esquerdo.
