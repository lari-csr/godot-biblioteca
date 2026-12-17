class_name ThrownStone
extends Node2D
## Pedra jogada em arco. Para na parede e faz barulho onde cai (NoiseEvent),
## o que chama os inimigos para investigar.

@export var distance: float = 90.0
@export var flight_time: float = 0.45
@export var noise_radius: float = 110.0
@export var noise_strength: float = 0.4

var direction: Vector2 = Vector2.RIGHT
var _from: Vector2
var _to: Vector2
var _t: float = 0.0


func _ready() -> void:
	z_index = 10
	_from = global_position
	# Para antes da parede (raio contra a camada 1).
	var target := _from + direction * distance
	var q := PhysicsRayQueryParameters2D.create(_from, target, 1)
	var hit := get_world_2d().direct_space_state.intersect_ray(q)
	_to = (hit.position - direction * 4.0) if not hit.is_empty() else target


func _physics_process(delta: float) -> void:
	_t += delta / flight_time
	if _t >= 1.0:
		global_position = _to
		NoiseEvent.make(get_parent(), _to, noise_radius, noise_strength)
		Puff.spawn(get_parent(), _to, Color(0.7, 0.7, 0.75), 5, 8)
		queue_free()
		return
	global_position = _from.lerp(_to, _t)
	queue_redraw()


func _draw() -> void:
	var h := sin(_t * PI) * 18.0
	draw_circle(Vector2.ZERO, 2.0, Color(0, 0, 0, 0.3))
	draw_circle(Vector2(0, -h), 2.5, Color(0.6, 0.6, 0.65))
	draw_circle(Vector2(-0.8, -h - 0.8), 1.0, Color(0.8, 0.8, 0.85))
