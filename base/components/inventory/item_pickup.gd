@tool
class_name ItemPickup
extends Area2D
## Item no chão: quando o corpo entra, emite "collected". Quem ouve decide o que fazer
## (ex.: inventory.add_item(item)). Se "inventory" estiver definido, adiciona sozinho.

signal collected(pickup: ItemPickup, body: Node2D)

@export var item: ItemData:
	set(v):
		item = v
		_update_visual()
@export var amount := 1
@export var inventory: Inventory ## Opcional: adiciona direto neste inventário.

@onready var _visual: Polygon2D = $Visual


func _ready() -> void:
	_update_visual()
	if Engine.is_editor_hint():
		return
	body_entered.connect(_on_body_entered)
	# Flutua para cima e para baixo.
	var tw := create_tween().set_loops()
	tw.tween_property(_visual, "position:y", -4.0, 0.6).set_trans(Tween.TRANS_SINE)
	tw.tween_property(_visual, "position:y", 4.0, 0.6).set_trans(Tween.TRANS_SINE)


func _update_visual() -> void:
	if is_node_ready() and item:
		_visual.color = item.color


func _on_body_entered(body: Node2D) -> void:
	if item == null:
		return
	if inventory and not inventory.add_item(item, amount):
		return # inventário cheio: fica no chão
	collected.emit(self, body)
	set_deferred("monitoring", false)
	queue_free()
