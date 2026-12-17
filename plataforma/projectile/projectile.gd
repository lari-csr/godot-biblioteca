extends Area2D
## Tiro reto. Some ao bater no mundo; em quem tem die(), chama die().

signal hit(body: Node2D)

@export var speed := 240.0
@export var direction := Vector2.LEFT
@export var lifetime := 4.0
@export var radius := 6.0
@export var color := Color(1.0, 0.55, 0.2)


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	queue_redraw()


func _physics_process(delta: float) -> void:
	position += direction * speed * delta
	lifetime -= delta
	if lifetime <= 0.0:
		queue_free()


func _on_body_entered(body: Node2D) -> void:
	if body.has_method("die"):
		body.call("die")
	hit.emit(body)
	queue_free()


func _draw() -> void:
	draw_circle(Vector2.ZERO, radius, color)
	draw_circle(Vector2.ZERO, radius * 0.5, Color(1, 1, 0.8))
