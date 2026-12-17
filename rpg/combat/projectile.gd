class_name Projectile
extends Area2D
## Projétil (ex.: bola de fogo). Acerta o primeiro corpo com receive_hit().

@export var speed: float = 380.0
@export var damage: float = 10.0
@export var lifetime: float = 1.2
@export var color: Color = Color(1.0, 0.5, 0.15)
@export var effect: StatusEffectData

var direction: Vector2 = Vector2.RIGHT
var _t: float = 0.0


func _ready() -> void:
	collision_layer = 0
	collision_mask = (1 << 2) | 1  # inimigos e mundo
	var shape := CollisionShape2D.new()
	var c := CircleShape2D.new()
	c.radius = 8.0
	shape.shape = c
	add_child(shape)
	body_entered.connect(_on_body)


func _physics_process(delta: float) -> void:
	position += direction * speed * delta
	_t += delta
	if _t >= lifetime:
		queue_free()
	queue_redraw()


func _on_body(body: Node) -> void:
	if body.has_method("receive_hit"):
		body.call("receive_hit", damage, effect, global_position - direction * 20.0)
	queue_free()


func _draw() -> void:
	for i in 4:
		draw_circle(-direction * i * 6.0, 8.0 - i * 1.5, Color(color, 1.0 - i * 0.22))
	draw_circle(Vector2.ZERO, 4.0, Color(1, 1, 0.7))
