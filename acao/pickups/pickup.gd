class_name Pickup
extends Node2D
## Item no chão. Sem física: só distância até o alvo.
## Com data.magnet, é puxado quando o alvo chega perto (alvo.magnet_radius).
## O alvo precisa de collect(data).

@export var data: PickupData:
	set(value):
		data = value
		queue_redraw()
@export var target: Node2D
@export var collect_radius: float = 10.0
@export var pull_speed: float = 260.0

var _vel: Vector2 = Vector2.ZERO
var _time: float = 0.0
var _life: float = 0.0
var _pulled: bool = false


func _ready() -> void:
	_life = data.lifetime if data else 0.0
	# Sai pulando de onde nasceu.
	_vel = Vector2.RIGHT.rotated(randf() * TAU) * randf_range(30, 80)


func _physics_process(delta: float) -> void:
	_time += delta
	queue_redraw()
	position += _vel * delta
	_vel = _vel.move_toward(Vector2.ZERO, 200.0 * delta)
	if _life > 0.0:
		_life -= delta
		if _life <= 0.0:
			queue_free()
			return
	if not is_instance_valid(target) or not data:
		return
	var to := target.global_position - global_position
	var radius: float = target.get("magnet_radius") if target.get("magnet_radius") != null else 0.0
	if data.magnet and (_pulled or to.length() < radius):
		_pulled = true
		_vel = to.normalized() * pull_speed
	if to.length() < collect_radius:
		target.collect(data)
		queue_free()


func _draw() -> void:
	if not data:
		return
	# Pisca nos últimos 2 segundos.
	if _life > 0.0 and _life < 2.0 and fmod(_time, 0.2) < 0.1:
		return
	var bob := roundf(sin(_time * 5.0) * 1.5) - 3.0
	draw_circle(Vector2(0, 3), 3.5, Color(0, 0, 0, 0.3))
	var c := data.color
	var at := Vector2(0, bob)
	match data.kind:
		PickupData.Kind.COIN:
			draw_circle(at, 3.5, c.darkened(0.4))
			draw_circle(at, 2.6, c)
			draw_rect(Rect2(at + Vector2(-0.5, -1.5), Vector2(1, 3)), c.darkened(0.4))
		PickupData.Kind.HEAL:
			draw_rect(Rect2(at + Vector2(-5, -1.8), Vector2(10, 3.6)), c)
			draw_rect(Rect2(at + Vector2(-1.8, -5), Vector2(3.6, 10)), c)
		PickupData.Kind.SPEED:
			draw_circle(at, 6.0, c.darkened(0.5))
			draw_colored_polygon(PackedVector2Array([at + Vector2(1, -5), at + Vector2(-3, 1), at + Vector2(0, 1),
				at + Vector2(-1, 5), at + Vector2(3, -1), at + Vector2(0, -1)]), c)
		PickupData.Kind.TRIPLE:
			draw_circle(at, 6.0, c.darkened(0.5))
			for i in 3:
				draw_circle(at + Vector2(-3.5 + i * 3.5, 1 if i == 1 else -1), 1.5, c)
