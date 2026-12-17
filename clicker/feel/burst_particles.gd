class_name BurstParticles
extends Node2D
## Partículas simples desenhadas em código. burst(posição, quantidade, cor).
## Um único nó para todas: barato mesmo com muitos cliques.

@export var speed_min: float = 140.0
@export var speed_max: float = 360.0
@export var gravity: float = 600.0
@export var life: float = 0.6
@export var size_min: float = 3.0
@export var size_max: float = 7.0
@export var max_particles: int = 400

## Cada partícula: [posição, velocidade, idade, tamanho, cor]
var _parts: Array[Array] = []


func burst(global_pos: Vector2, amount: int = 10, color: Color = Color.WHITE) -> void:
	var p := to_local(global_pos)
	for i in amount:
		if _parts.size() >= max_particles:
			_parts.pop_front()
		var dir := Vector2.from_angle(randf() * TAU)
		var c := color.lightened(randf() * 0.4)
		_parts.append([p, dir * randf_range(speed_min, speed_max) + Vector2(0, -120),
			0.0, randf_range(size_min, size_max), c])


func _process(delta: float) -> void:
	if _parts.is_empty():
		return
	for i in range(_parts.size() - 1, -1, -1):
		var pt: Array = _parts[i]
		pt[2] = float(pt[2]) + delta
		if float(pt[2]) >= life:
			_parts.remove_at(i)
			continue
		var v: Vector2 = pt[1]
		v.y += gravity * delta
		pt[1] = v
		pt[0] = (pt[0] as Vector2) + v * delta
	queue_redraw()


func _draw() -> void:
	for pt in _parts:
		var k := float(pt[2]) / life
		var s := float(pt[3]) * (1.0 - k)
		var col: Color = pt[4]
		col.a = 1.0 - k
		var p: Vector2 = pt[0]
		draw_rect(Rect2(p - Vector2(s, s) / 2.0, Vector2(s, s)), col)
