class_name FlagToggle
extends Node2D
## Mostra os filhos só quando a variável está ligada (ou desligada).
## Ex.: a porta aberta, a gaveta aberta, a mancha que apareceu.

@export var flag: String = ""
## Desligado: mostra quando a variável NÃO está ligada.
@export var show_when_set: bool = true


func refresh(flags: Dictionary) -> void:
	visible = flags.has(flag) == show_when_set
