class_name ChestWindow
extends GameWindow
## Baú e mochila lado a lado. Arraste ou clique direito para passar de um para o outro.

var player_inv: Inventory
var _chest_grid: InventoryGrid
var _player_grid: InventoryGrid
var _chest: Inventory


func _init() -> void:
	super("Baú", Vector2(780, 360))


func setup(p_inv: Inventory, equipment: Equipment) -> void:
	player_inv = p_inv
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 24)
	body.add_child(row)
	var a := VBoxContainer.new()
	row.add_child(a)
	a.add_child(UiKit.label("Baú", 17, UiKit.GOLD))
	_chest_grid = InventoryGrid.new()
	_chest_grid.columns = 5
	_chest_grid.compare = equipment
	a.add_child(_chest_grid)
	var b := VBoxContainer.new()
	row.add_child(b)
	b.add_child(UiKit.label("Mochila", 17, UiKit.GOLD))
	_player_grid = InventoryGrid.new()
	_player_grid.columns = 6
	_player_grid.compare = equipment
	b.add_child(_player_grid)
	_player_grid.set_inventory(player_inv)
	_player_grid.activated.connect(func(v: SlotView) -> void: _send(v, _chest))
	body.add_child(UiKit.label("Clique direito: passa para o outro lado · Shift+arrastar: metade", 12, UiKit.TEXT_DIM))


func open_chest(chest_inv: Inventory) -> void:
	if _chest != chest_inv:
		_chest = chest_inv
		_chest_grid.set_inventory(chest_inv)
		_chest_grid.activated.connect(func(v: SlotView) -> void: _send(v, player_inv))
	open()


func _send(v: SlotView, to: Inventory) -> void:
	var s := v.stack()
	if s == null or to == null:
		return
	var left := to.add_stack(s)
	if left == 0:
		v.inventory.set_slot(v.index, null)
	else:
		s.count = left
		v.inventory.changed.emit()


func refresh() -> void:
	if _chest_grid.inventory:
		_chest_grid.refresh()
	_player_grid.refresh()
