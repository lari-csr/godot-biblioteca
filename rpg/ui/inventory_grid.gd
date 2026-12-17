class_name InventoryGrid
extends GridContainer
## Grade que mostra um Inventory. Repassa `activated` (clique direito) de cada espaço.

signal activated(view: SlotView)

@export var inventory: Inventory
@export var compare: Equipment
var extra_hint: Callable
var views: Array[SlotView] = []


func _ready() -> void:
	if columns <= 1:
		columns = 6
	add_theme_constant_override("h_separation", 4)
	add_theme_constant_override("v_separation", 4)
	if inventory:
		set_inventory(inventory)


func set_inventory(inv: Inventory) -> void:
	if inventory and inventory.changed.is_connected(refresh):
		inventory.changed.disconnect(refresh)
	inventory = inv
	for v in views:
		v.queue_free()
	views.clear()
	for i in inv.slots.size():
		var v := SlotView.new()
		v.inventory = inv
		v.index = i
		v.compare = compare
		v.extra_hint = extra_hint
		v.activated.connect(activated.emit)
		add_child(v)
		views.append(v)
	inv.changed.connect(refresh)


func refresh() -> void:
	for v in views:
		v.refresh()
