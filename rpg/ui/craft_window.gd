class_name CraftWindow
extends GameWindow
## Forja: receitas com o que tem e o que falta. "Criar" só libera com tudo.

signal message(text: String, good: bool)

var inventory: Inventory
var wallet: Wallet
var equipment: Equipment
var recipes: Array[RecipeData] = []

var _list: VBoxContainer
var _grid: InventoryGrid


func _init() -> void:
	super("Forja", Vector2(900, 460))


func setup(p_inv: Inventory, p_wallet: Wallet, p_equip: Equipment) -> void:
	inventory = p_inv
	wallet = p_wallet
	equipment = p_equip
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 24)
	body.add_child(row)
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(500, 380)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	row.add_child(scroll)
	_list = VBoxContainer.new()
	_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_list.add_theme_constant_override("separation", 6)
	scroll.add_child(_list)
	var right := VBoxContainer.new()
	row.add_child(right)
	right.add_child(UiKit.label("Mochila", 17, UiKit.GOLD))
	_grid = InventoryGrid.new()
	_grid.columns = 6
	_grid.compare = equipment
	right.add_child(_grid)
	_grid.set_inventory(inventory)
	inventory.changed.connect(func() -> void: if visible: refresh())


func open_recipes(list: Array[RecipeData], title: String) -> void:
	recipes = list
	set_title(title)
	open()


func refresh() -> void:
	for c in _list.get_children():
		c.queue_free()
	for r in recipes:
		_list.add_child(_row(r))
	_grid.refresh()


func _row(r: RecipeData) -> Control:
	var panel := PanelContainer.new()
	var can := Crafting.can_craft(r, inventory, wallet)
	panel.add_theme_stylebox_override("panel", UiKit.panel_style(Color(0.13, 0.14, 0.2), UiKit.GOOD if can else UiKit.BORDER, 6, 8))
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 10)
	panel.add_child(h)
	var icon := Control.new()
	icon.custom_minimum_size = Vector2(40, 40)
	icon.draw.connect(func() -> void: ItemIcon.draw(icon, r.result, Rect2(2, 2, 36, 36)))
	h.add_child(icon)
	var parts: Array[String] = []
	for ing in r.ingredients:
		var have := inventory.count_item(ing.item)
		parts.append("[color=#%s]%s %d/%d[/color]" % [UiKit.hex(UiKit.GOOD if have >= ing.count else UiKit.BAD),
			ing.item.display_name, have, ing.count])
	if r.gold_cost > 0:
		parts.append("[color=#%s]%d moedas[/color]" % [UiKit.hex(UiKit.GOLD if wallet.can_pay(r.gold_cost) else UiKit.BAD), r.gold_cost])
	var title := "[color=#%s]%s[/color]%s" % [UiKit.hex(r.result.rarity_color()), r.result.display_name,
		" ×%d" % r.result_count if r.result_count > 1 else ""]
	var info := UiKit.rich(title + "\n[font_size=13]" + "  ·  ".join(parts) + "[/font_size]")
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(info)
	var b := UiKit.button("Criar", func() -> void:
		var err := Crafting.craft(r, inventory, wallet)
		message.emit("Criou %s" % r.result.display_name if err == "" else err, err == ""))
	b.disabled = not can
	var miss := Crafting.missing(r, inventory)
	if not miss.is_empty():
		var t: Array[String] = []
		for m in miss:
			t.append("%s (faltam %d)" % [m.item.display_name, int(m.need) - int(m.have)])
		b.tooltip_text = "Falta: " + ", ".join(t)
	h.add_child(b)
	return panel
