# Checkpoint

**O que faz:** uma bandeira que, ao ser tocada, vira o novo ponto de renascer.

## Arquivos
- `checkpoint.gd` + `checkpoint.tscn`: uma `Area2D` com a bandeira (`Flag`).

## Como funciona
1. O jogador encosta → `activate()`.
2. A bandeira muda de cor, dá um pulinho e emite `activated(checkpoint)`.
3. A fase ouve o sinal e guarda `respawn_position`, que é onde o jogador renasce.
4. A fase chama `deactivate()` no checkpoint anterior.

## Para usar
```gdscript
cp.activated.connect(func(c): respawn = c.respawn_position)
```
- Ao carregar um save, use `activate(true)`: ativa sem tocar som e sem emitir o sinal.

## Para mudar
- `inactive_color`, `active_color`: cores da bandeira.
- `respawn_offset`: onde o jogador reaparece, relativo à bandeira.

## Precisa de
O jogador na camada de colisão 2.
