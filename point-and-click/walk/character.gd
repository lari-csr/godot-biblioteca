class_name AdventureCharacter
extends Node2D
## Personagem que anda pelo caminho da WalkArea e fica menor ao ir para o fundo.
## A origem fica nos pés. Desenhado com formas simples.

signal arrived

@export var speed: float = 110.0
## Tamanho no fundo (y = far_y) e na frente (y = near_y). A sala pode trocar.
@export var far_scale: float = 0.55
@export var near_scale: float = 1.0
@export var far_y: float = 150.0
@export var near_y: float = 290.0
@export var body_color: Color = Color(0.35, 0.55, 0.9)

var walk_area: WalkArea
var _path: PackedVector2Array = PackedVector2Array()
var _time: float = 0.0
var _facing: float = 1.0


func is_walking() -> bool:
	return not _path.is_empty()


## Anda até point (desvia dos obstáculos). Emite arrived ao chegar.
func walk_to(point: Vector2) -> void:
	if walk_area:
		_path = walk_area.find_path(position, point)
	else:
		_path = PackedVector2Array([point])
	if _path.is_empty():
		arrived.emit.call_deferred()


func stop() -> void:
	_path = PackedVector2Array()


## Coloca no lugar na hora (entrada da sala).
func place(point: Vector2) -> void:
	_path = PackedVector2Array()
	position = walk_area.closest_point(point) if walk_area else point
	_update_scale()


func _process(delta: float) -> void:
	if _path.is_empty():
		_time = 0.0
		queue_redraw()
		return
	_time += delta
	# Mais longe = menor e mais devagar (dá ideia de profundidade).
	var step := speed * scale.y * delta
	while step > 0.0 and not _path.is_empty():
		var target := _path[0]
		var d := position.distance_to(target)
		if absf(target.x - position.x) > 0.5:
			_facing = signf(target.x - position.x)
		if d <= step:
			position = target
			step -= d
			_path.remove_at(0)
		else:
			position += (target - position) / d * step
			step = 0.0
	_update_scale()
	queue_redraw()
	if _path.is_empty():
		arrived.emit()


func _update_scale() -> void:
	var t := clampf(inverse_lerp(far_y, near_y, position.y), 0.0, 1.0)
	scale = Vector2.ONE * lerpf(far_scale, near_scale, t)


func _draw() -> void:
	var bob := absf(sin(_time * 12.0)) * 2.0
	var leg := sin(_time * 12.0) * 4.0
	# Sombra.
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(1, 0.35))
	draw_circle(Vector2.ZERO, 12.0, Color(0, 0, 0, 0.3))
	draw_set_transform(Vector2.ZERO)
	# Pernas.
	draw_line(Vector2(-4, -18), Vector2(-4 + leg, 0), Color(0.15, 0.15, 0.25), 4.0)
	draw_line(Vector2(4, -18), Vector2(4 - leg, 0), Color(0.15, 0.15, 0.25), 4.0)
	# Corpo e cabeça.
	draw_rect(Rect2(-9, -46 - bob, 18, 30), body_color)
	draw_circle(Vector2(0, -56 - bob), 9.0, Color(0.95, 0.8, 0.65))
	draw_circle(Vector2(3.5 * _facing, -57 - bob), 1.5, Color.BLACK)
	draw_rect(Rect2(-9, -66 - bob, 18, 5), Color(0.35, 0.2, 0.1))
