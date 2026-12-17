class_name SlotView
extends Control
## Um espaço de item (do inventário ou de equipamento) com arrastar e soltar.
## Arrastar: pilha toda. Shift: metade. Ctrl: 1. Clique direito: `activated`.

signal activated(view: SlotView)
signal moved(from: SlotView, to: SlotView)

enum Mode { INVENTORY, EQUIPMENT }

var mode: Mode = Mode.INVENTORY
var inventory: Inventory
var index: int = 0
var equipment: Equipment
var slot: int = ItemData.Slot.NONE
## Equipamento do jogador, para comparar na dica.
var compare: Equipment
## Linha extra na dica (ex.: preço de venda). Recebe a pilha, devolve texto.
var extra_hint: Callable

const SIZE := 52.0


func _ready() -> void:
	custom_minimum_size = Vector2(SIZE, SIZE)
	mouse_filter = Control.MOUSE_FILTER_STOP
	refresh()


func stack() -> ItemStack:
	if mode == Mode.INVENTORY:
		return inventory.get_slot(index) if inventory else null
	return equipment.get_item(slot) if equipment else null


func refresh() -> void:
	tooltip_text = " " if stack() else ""
	queue_redraw()


func _draw() -> void:
	var s := stack()
	var r := Rect2(Vector2.ZERO, size)
	draw_rect(r, Color(0.14, 0.15, 0.22))
	var border := Color(0.3, 0.32, 0.42)
	if s:
		border = s.item.rarity_color()
		if s.item.rarity != ItemData.Rarity.COMMON:
			draw_rect(r.grow(-2), Color(border, 0.15))
		ItemIcon.draw(self, s.item, r.grow(-9))
		if s.count > 1:
			var f := get_theme_default_font()
			draw_string_outline(f, Vector2(4, size.y - 5), str(s.count), HORIZONTAL_ALIGNMENT_RIGHT, size.x - 8, 13, 3, Color.BLACK)
			draw_string(f, Vector2(4, size.y - 5), str(s.count), HORIZONTAL_ALIGNMENT_RIGHT, size.x - 8, 13, Color.WHITE)
	elif mode == Mode.EQUIPMENT:
		var f := get_theme_default_font()
		draw_string(f, Vector2(0, size.y / 2 + 4), ItemData.SLOT_NAMES[slot], HORIZONTAL_ALIGNMENT_CENTER, size.x, 10, Color(1, 1, 1, 0.3))
	draw_rect(r, border, false, 2.0)


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_RIGHT or (mb.button_index == MOUSE_BUTTON_LEFT and mb.double_click):
			if stack():
				activated.emit(self)
				accept_event()


func _get_drag_data(_pos: Vector2) -> Variant:
	var s := stack()
	if s == null:
		return null
	var amount := s.count
	if Input.is_key_pressed(KEY_SHIFT):
		amount = ceili(s.count / 2.0)
	elif Input.is_key_pressed(KEY_CTRL):
		amount = 1
	var preview := Control.new()
	var it := s.item
	var n := amount
	preview.draw.connect(func() -> void:
		ItemIcon.draw(preview, it, Rect2(-20, -20, 40, 40))
		if n > 1:
			preview.draw_string(ThemeDB.fallback_font, Vector2(6, 22), str(n), HORIZONTAL_ALIGNMENT_LEFT, -1, 14))
	set_drag_preview(preview)
	return {"from": self, "amount": amount}


func _can_drop_data(_pos: Vector2, data: Variant) -> bool:
	return data is Dictionary and data.has("from") and data.from is SlotView \
		and ItemMover.can_move(data.from, self)


func _drop_data(_pos: Vector2, data: Variant) -> void:
	var from: SlotView = data.from
	if ItemMover.move(from, self, int(data.amount)):
		moved.emit(from, self)


func _make_custom_tooltip(_for_text: String) -> Object:
	var s := stack()
	if s == null:
		return null
	var eq: ItemStack = null
	if compare and s.item.is_equipment():
		eq = compare.get_item(s.item.slot)
	var extra := String(extra_hint.call(s)) if extra_hint.is_valid() else ""
	return ItemTooltip.build(s, eq, extra)
