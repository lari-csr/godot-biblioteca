class_name Effects
extends Node2D
## Partículas, anéis de explosão e números de dano, tudo desenhado num
## _draw só e reaproveitado (sem criar nós). Chame burst(), ring(), number().

@export var max_particles: int = 1200
@export var max_numbers: int = 80
## Liga e desliga os números de dano.
@export var numbers_enabled: bool = true
@export var particles_enabled: bool = true


class Particle:
	var pos: Vector2
	var vel: Vector2
	var life: float
	var max_life: float
	var size: float
	var color: Color


class Number:
	var pos: Vector2
	var text: String
	var life: float
	var color: Color
	var big: bool


class Ring:
	var pos: Vector2
	var radius: float
	var life: float
	var color: Color


var _particles: Array[Particle] = []
var _numbers: Array[Number] = []
var _rings: Array[Ring] = []
var _free_particles: Array[Particle] = []
const NUMBER_LIFE := 0.7
const RING_LIFE := 0.35


func _ready() -> void:
	z_index = 20
	for i in max_particles:
		_free_particles.append(Particle.new())


## Faíscas espalhadas. dir vazio = para todos os lados; com dir, num cone.
func burst(pos: Vector2, color: Color, count: int = 8, speed: float = 120.0,
		dir: Vector2 = Vector2.ZERO, cone_degrees: float = 70.0, size: float = 2.0) -> void:
	if not particles_enabled:
		return
	for i in count:
		var p: Particle = _free_particles.pop_back() if not _free_particles.is_empty() else _particles.pop_front()
		var a := randf() * TAU
		if dir != Vector2.ZERO:
			a = dir.angle() + deg_to_rad(randf_range(-cone_degrees, cone_degrees) / 2.0)
		p.pos = pos
		p.vel = Vector2.RIGHT.rotated(a) * speed * randf_range(0.4, 1.0)
		p.max_life = randf_range(0.2, 0.45)
		p.life = p.max_life
		p.size = size * randf_range(0.7, 1.3)
		p.color = color
		_particles.append(p)


## Anel que cresce (explosão).
func ring(pos: Vector2, radius: float, color: Color) -> void:
	var r := Ring.new()
	r.pos = pos
	r.radius = radius
	r.life = RING_LIFE
	r.color = color
	_rings.append(r)


## Número de dano que sobe e some.
func number(pos: Vector2, amount: int, color: Color = Color.WHITE, big: bool = false) -> void:
	if not numbers_enabled:
		return
	if _numbers.size() >= max_numbers:
		_numbers.pop_front()
	var n := Number.new()
	n.pos = pos + Vector2(randf_range(-4, 4), -6)
	n.text = str(amount)
	n.life = NUMBER_LIFE
	n.color = color
	n.big = big
	_numbers.append(n)


func clear() -> void:
	for p in _particles:
		_free_particles.append(p)
	_particles.clear()
	_numbers.clear()
	_rings.clear()


func _process(delta: float) -> void:
	var i := _particles.size() - 1
	while i >= 0:
		var p := _particles[i]
		p.life -= delta
		if p.life <= 0.0:
			_particles[i] = _particles[_particles.size() - 1]
			_particles.pop_back()
			_free_particles.append(p)
		else:
			p.pos += p.vel * delta
			p.vel *= 1.0 - 6.0 * delta  # atrito
		i -= 1
	for j in range(_numbers.size() - 1, -1, -1):
		_numbers[j].life -= delta
		_numbers[j].pos.y -= 30.0 * delta
		if _numbers[j].life <= 0.0:
			_numbers.remove_at(j)
	for j in range(_rings.size() - 1, -1, -1):
		_rings[j].life -= delta
		if _rings[j].life <= 0.0:
			_rings.remove_at(j)
	queue_redraw()


func _draw() -> void:
	for r in _rings:
		var k := 1.0 - r.life / RING_LIFE
		draw_circle(r.pos, r.radius * (0.3 + 0.7 * k), Color(r.color, 0.25 * (1.0 - k)))
		draw_arc(r.pos, r.radius * (0.3 + 0.7 * k), 0, TAU, 32, Color(r.color, 1.0 - k), 2.0)
	for p in _particles:
		var k := p.life / p.max_life
		var s := p.size * (0.4 + 0.6 * k)
		draw_rect(Rect2(p.pos - Vector2(s, s) / 2.0, Vector2(s, s)), Color(p.color, k))
	var font := ThemeDB.fallback_font
	for n in _numbers:
		var k := n.life / NUMBER_LIFE
		var size := 10 if n.big else 8
		var w := font.get_string_size(n.text, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
		var at := n.pos - Vector2(w / 2.0, 0)
		var a := clampf(k * 2.5, 0.0, 1.0)
		draw_string_outline(font, at, n.text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, 3, Color(0, 0, 0, a))
		draw_string(font, at, n.text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, Color(n.color, a))
