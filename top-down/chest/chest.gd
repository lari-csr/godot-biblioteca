class_name Chest
extends StaticBody2D
## Baú: ao interagir abre e entrega o item (collect(item) no jogador).
## Camada 1 "mundo". Precisa de um Interactable filho.

signal opened(item: ItemData)

@export var item: ItemData
@export var is_open: bool = false


func _ready() -> void:
	$Interactable.interacted.connect(_on_interacted)
	_refresh()


func _on_interacted(by: Node2D) -> void:
	if is_open:
		return
	is_open = true
	_refresh()
	if item:
		if by.has_method("collect"):
			by.collect(item)
		_show_item()
	opened.emit(item)


func _refresh() -> void:
	$Lid.visible = not is_open
	$Open.visible = is_open
	$Interactable.enabled = not is_open


## O item sobe do baú com o nome e some.
func _show_item() -> void:
	var icon := ItemIcon.new()
	icon.item = item
	icon.position = Vector2(0, -12)
	icon.z_index = 20
	var label := Label.new()
	label.text = "+ " + item.display_name
	var ls := LabelSettings.new()
	ls.font_size = 8
	ls.outline_size = 3
	ls.outline_color = Color.BLACK
	label.label_settings = ls
	label.position = Vector2(-30, -20)
	label.size = Vector2(60, 10)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	icon.add_child(label)
	add_child(icon)
	var tw := icon.create_tween()
	tw.tween_property(icon, "position:y", -26.0, 0.4).set_ease(Tween.EASE_OUT)
	tw.tween_interval(0.9)
	tw.tween_property(icon, "modulate:a", 0.0, 0.3)
	tw.tween_callback(icon.queue_free)
