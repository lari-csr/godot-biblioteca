class_name InventoryBar
extends HBoxContainer
## Mostra os itens de um Inventory como quadradinhos com quantidade.

@export var inventory: Inventory:
	set(v):
		if inventory and inventory.changed.is_connected(refresh):
			inventory.changed.disconnect(refresh)
		inventory = v
		if inventory and is_inside_tree():
			inventory.changed.connect(refresh)
			refresh()
@export var slot_size := Vector2(40, 40)


func _ready() -> void:
	if inventory and not inventory.changed.is_connected(refresh):
		inventory.changed.connect(refresh)
	refresh()


func refresh() -> void:
	for c in get_children():
		c.queue_free()
	if inventory == null:
		return
	for s in inventory.slots:
		var item: ItemData = s.item
		var box := Panel.new()
		box.custom_minimum_size = slot_size
		box.tooltip_text = item.display_name
		var pic: Control
		if item.icon:
			var tr := TextureRect.new()
			tr.texture = item.icon
			tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			pic = tr
		else:
			var cr := ColorRect.new()
			cr.color = item.color
			pic = cr
		box.add_child(pic)
		pic.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 6)
		var lbl := Label.new()
		lbl.text = str(s.amount) if s.amount > 1 else ""
		lbl.add_theme_font_size_override("font_size", 14)
		lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		lbl.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
		box.add_child(lbl)
		lbl.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 2)
		add_child(box)
