class_name Chest
extends StaticBody2D
## Baú: guarda itens num Inventory próprio. Interagir emite `opened`.

signal opened(chest: Chest)

@export var slots: int = 20
@export var color: Color = Color(0.55, 0.35, 0.18)

var inventory: Inventory


func _ready() -> void:
	collision_layer = 1
	collision_mask = 0
	var shape := CollisionShape2D.new()
	var r := RectangleShape2D.new()
	r.size = Vector2(34, 24)
	shape.shape = r
	add_child(shape)
	inventory = Inventory.new()
	inventory.name = "Inventory"
	inventory.size = slots
	add_child(inventory)
	var inter := Interactable.new()
	inter.prompt = "Abrir baú"
	inter.interacted.connect(func(_by: Node) -> void: opened.emit(self))
	add_child(inter)


func _draw() -> void:
	draw_rect(Rect2(-18, -10, 36, 26), Color(0, 0, 0, 0.25))
	draw_rect(Rect2(-17, -14, 34, 24), color)
	draw_rect(Rect2(-17, -14, 34, 8), color.lightened(0.15))
	draw_rect(Rect2(-17, -14, 34, 24), color.darkened(0.4), false, 2.0)
	draw_rect(Rect2(-3, -8, 6, 7), Color(0.9, 0.75, 0.3))
