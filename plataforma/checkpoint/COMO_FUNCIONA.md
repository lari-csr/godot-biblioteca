# Checkpoint

**O que faz:** uma bandeira que vira o novo ponto de renascer.

## Arquivos
- `checkpoint.gd` + `.tscn`: uma `Area2D` no grupo `checkpoint`.

## Como funciona
1. O jogador encosta → `activate()`.
2. A bandeira fica verde, dá um pulinho e emite `activated(checkpoint)`.
3. A fase guarda `respawn_position` e desativa o checkpoint anterior.

## Para usar
A fase acha todos pelo grupo:
```gdscript
for cp in get_tree().get_nodes_in_group("checkpoint"):
	cp.activated.connect(_on_checkpoint)
```

## Para mudar
- `respawn_offset`: onde o jogador reaparece, relativo à base.
- `inactive_color`, `active_color`.

## Precisa de
O jogador na camada 2.
