class_name TriggerArea
extends Area3D
## Dispara `triggered` quando um corpo do grupo entra (ex.: o jogador).

signal triggered(body: Node3D)
signal left(body: Node3D)

@export var group := &"player"  ## vazio = qualquer corpo
@export var once := false  ## dispara só na primeira vez

var _done := false


func _ready() -> void:
	body_entered.connect(_on_enter)
	body_exited.connect(func(b: Node3D) -> void:
		if _accepts(b):
			left.emit(b))


func _on_enter(b: Node3D) -> void:
	if not _accepts(b) or (once and _done):
		return
	_done = true
	triggered.emit(b)


func _accepts(b: Node3D) -> bool:
	return group == &"" or b.is_in_group(group)
