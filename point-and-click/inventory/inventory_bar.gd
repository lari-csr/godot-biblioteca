class_name InventoryBar
extends Control
## Barra de itens. Clique esquerdo: escolhe o item (ou combina com o da mão).
## Clique direito: olha o item. Mostra o item escolhido em destaque.

signal item_clicked(item: ItemData, right: bool)

@export var slot_size: float = 40.0
@export var gap: float = 6.0
@export var bg_color: Color = Color(0.07, 0.06, 0.1, 0.92)
@export var slot_color: Color = Color(0.18, 0.16, 0.24)

var items: Array[ItemData] = []:
	set(v):
		items = v
		queue_redraw()
var selected: ItemData:
	set(v):
		selected = v
		queue_redraw()
var hovered: int = -1


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP


## Centro do espaço do item na tela (para o item voar até lá).
func slot_center(index: int) -> Vector2:
	return global_position + Vector2(gap + slot_size / 2.0 + index * (slot_size + gap), size.y / 2.0)


func slot_at(local: Vector2) -> int:
	for i in items.size():
		var c := slot_center(i) - global_position
		if Rect2(c - Vector2.ONE * slot_size / 2.0, Vector2.ONE * slot_size).has_point(local):
			return i
	return -1


func item_at(local: Vector2) -> ItemData:
	var i := slot_at(local)
	return items[i] if i >= 0 else null


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		var h := slot_at(event.position)
		if h != hovered:
			hovered = h
			queue_redraw()
	var mb := event as InputEventMouseButton
	if mb and mb.pressed and (mb.button_index == MOUSE_BUTTON_LEFT or mb.button_index == MOUSE_BUTTON_RIGHT):
		accept_event()
		var it := item_at(mb.position)
		if it:
			item_clicked.emit(it, mb.button_index == MOUSE_BUTTON_RIGHT)
		elif mb.button_index == MOUSE_BUTTON_RIGHT:
			item_clicked.emit(null, true)


func _notification(what: int) -> void:
	if what == NOTIFICATION_MOUSE_EXIT and hovered != -1:
		hovered = -1
		queue_redraw()


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), bg_color)
	draw_line(Vector2(0, 0), Vector2(size.x, 0), Color(1, 1, 1, 0.15), 1.0)
	var max_slots := int((size.x - gap) / (slot_size + gap))
	for i in max_slots:
		var c := slot_center(i) - global_position
		var r := Rect2(c - Vector2.ONE * slot_size / 2.0, Vector2.ONE * slot_size)
		draw_rect(r, slot_color.lightened(0.15) if i == hovered and i < items.size() else slot_color)
		if i < items.size():
			if items[i] == selected:
				draw_rect(r.grow(1), Color(1, 0.85, 0.3), false, 2.0)
			ItemIcon.draw_item(self, items[i], c, slot_size * 0.75)
