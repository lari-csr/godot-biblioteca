class_name Pickup
extends Area2D
## Item solto no chão. Encostou num corpo do grupo `player_group` que tenha
## o método receive_item(stack) -> int (sobra)? Ele pega.

signal collected(stack: ItemStack)

@export var item: ItemData
@export var count: int = 1
@export var player_group: StringName = &"player"

var stack: ItemStack
var _t: float = 0.0


## Cria um item no chão pronto para pôr na cena.
static func make(p_stack: ItemStack, pos: Vector2) -> Pickup:
	var p := Pickup.new()
	p.stack = p_stack
	p.position = pos
	return p


func _ready() -> void:
	if stack == null and item:
		stack = ItemStack.create(item, count)
	collision_layer = 1 << 3  # camada 4: interação
	collision_mask = 1 << 1   # camada 2: jogador
	var shape := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = 14.0
	shape.shape = circle
	add_child(shape)
	body_entered.connect(_on_body)
	_t = randf() * 3.0


func _process(delta: float) -> void:
	_t += delta
	queue_redraw()


func _on_body(body: Node) -> void:
	if not body.is_in_group(player_group) or not body.has_method("receive_item"):
		return
	var before := stack.count
	var left: int = body.call("receive_item", stack)
	if left < before:
		collected.emit(stack.copy(before - left))
	if left <= 0:
		queue_free()
	else:
		stack.count = left


func _draw() -> void:
	if stack == null:
		return
	var bob := sin(_t * 3.0) * 3.0
	draw_circle(Vector2(0, 10), 9.0, Color(0, 0, 0, 0.25))
	if stack.item.rarity != ItemData.Rarity.COMMON:
		draw_circle(Vector2(0, bob), 15.0 + sin(_t * 5.0) * 2.0, Color(stack.item.rarity_color(), 0.3))
	ItemIcon.draw(self, stack.item, Rect2(Vector2(-12, -12 + bob), Vector2(24, 24)))
	if stack.count > 1:
		draw_string(ThemeDB.fallback_font, Vector2(6, 14 + bob), str(stack.count), HORIZONTAL_ALIGNMENT_LEFT, -1, 11)
