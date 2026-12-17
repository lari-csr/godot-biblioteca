class_name Explosions
extends Node2D
## Explosões, faíscas, anéis e textos de pontos, todos num _draw só (sem nós).
## Os textos ficam sempre "em pé", mesmo com o Playfield girado.

## Quantas partículas no máximo (as mais velhas somem).
@export var max_particles := 600

var _parts: Array = []  # [pos, vel, vida, vida_total, tamanho, cor]
var _rings: Array = []  # [pos, raio_final, vida, vida_total, cor]
var _texts: Array = []  # [pos, texto, vida, cor]


## Explosão: size ~ tamanho do inimigo.
func explode(pos: Vector2, size := 12.0, color := Color(1, 0.6, 0.2)) -> void:
	var n := int(clampf(size * 1.2, 8, 60))
	for i in n:
		var v := Vector2.from_angle(randf() * TAU) * randf_range(20, 60 + size * 6)
		var c := color if randf() < 0.6 else Color(1, 0.95, 0.7)
		_add_part(pos, v, randf_range(0.25, 0.6), randf_range(1.5, 2.5 + size * 0.15), c)
	ring(pos, size * 2.5, Color(1, 0.9, 0.6), 0.3)


## Faísca pequena (tiro acertando, raspão).
func spark(pos: Vector2, color := Color.WHITE, n := 3) -> void:
	for i in n:
		_add_part(pos, Vector2.from_angle(randf() * TAU) * randf_range(40, 120), 0.15, 1.2, color)


func ring(pos: Vector2, radius: float, color := Color.WHITE, time := 0.35) -> void:
	_rings.append([pos, radius, time, time, color])


func text(pos: Vector2, s: String, color := Color.WHITE) -> void:
	_texts.append([pos, s, 0.8, color])


func clear() -> void:
	_parts.clear()
	_rings.clear()
	_texts.clear()


func _add_part(pos: Vector2, vel: Vector2, life: float, size: float, color: Color) -> void:
	if _parts.size() >= max_particles:
		_parts.pop_front()
	_parts.append([pos, vel, life, life, size, color])


func _process(delta: float) -> void:
	for p: Array in _parts:
		p[0] += p[1] * delta
		p[1] *= 1.0 - 3.0 * delta
		p[2] -= delta
	_parts = _parts.filter(func(p: Array) -> bool: return p[2] > 0.0)
	for r: Array in _rings:
		r[2] -= delta
	_rings = _rings.filter(func(r: Array) -> bool: return r[2] > 0.0)
	for t: Array in _texts:
		t[2] -= delta
	_texts = _texts.filter(func(t: Array) -> bool: return t[2] > 0.0)
	queue_redraw()


func _draw() -> void:
	for r: Array in _rings:
		var k: float = 1.0 - r[2] / r[3]
		draw_arc(r[0], r[1] * k, 0, TAU, 24, Color(r[4], 1.0 - k), 2.0)
	for p: Array in _parts:
		var k: float = p[2] / p[3]
		draw_circle(p[0], p[4] * (0.4 + k * 0.6), Color(p[5], k))
	var font := ThemeDB.fallback_font
	for t: Array in _texts:
		# Desfaz a rotação do Playfield para o texto ficar legível.
		var pos: Vector2 = t[0] - Vector2(0, (0.8 - t[2]) * 20.0)
		draw_set_transform(pos, -global_rotation)
		draw_string(font, Vector2(-20, 0), t[1], HORIZONTAL_ALIGNMENT_CENTER, 40, 8, Color(t[3], minf(1.0, t[2] * 2.0)))
	draw_set_transform(Vector2.ZERO)
