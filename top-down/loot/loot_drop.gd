class_name LootDrop
extends Node
## Solta um item ao chamar drop() (normalmente ao morrer ou quebrar).

## Cena do item no chão (precisa ter a propriedade "item" e, se quiser, pop()).
@export var pickup_scene: PackedScene
## Itens possíveis; um é sorteado.
@export var items: Array[ItemData] = []
@export_range(0.0, 1.0) var chance: float = 0.7


func drop(at: Vector2, parent: Node) -> void:
	if not pickup_scene or items.is_empty() or randf() > chance:
		return
	var pickup := pickup_scene.instantiate() as Node2D
	pickup.set("item", items.pick_random())
	pickup.position = at
	parent.add_child.call_deferred(pickup)
	if pickup.has_method("pop"):
		pickup.pop.call_deferred()
