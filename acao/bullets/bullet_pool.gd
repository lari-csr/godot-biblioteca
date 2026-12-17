class_name BulletPool
extends Node2D
## Projéteis reaproveitados: cada tiro é só um dado num array (sem nó, sem
## criar e apagar). A colisão é um raio por tiro por frame; o desenho é um
## _draw só para todos. Aguenta centenas de tiros na tela.
## Quem leva o tiro precisa de take_hit(damage: int, impulse: Vector2, point: Vector2).

## Avisa onde um tiro bateu (parede ou alvo), para partículas.
signal impact(point: Vector2, normal: Vector2, color: Color, target: Object)

## Máximo de tiros ao mesmo tempo. Se acabar, o tiro mais velho é reaproveitado.
@export var capacity: int = 800


class Bullet:
	var pos: Vector2
	var vel: Vector2
	var damage: int
	var mask: int
	var color: Color
	var radius: float
	var pierce: int
	var life: float
	var knockback: float
	var exclude: Array[RID] = []


var _free: Array[Bullet] = []
var _active: Array[Bullet] = []
var _query := PhysicsRayQueryParameters2D.new()


func _ready() -> void:
	for i in capacity:
		_free.append(Bullet.new())
	_query.collide_with_areas = false
	_query.collide_with_bodies = true


## Dispara um tiro. mask: camadas que o tiro acerta (paredes + alvos).
func fire(pos: Vector2, vel: Vector2, damage: int, mask: int, color: Color,
		radius: float = 2.5, pierce: int = 0, life: float = 1.5, knockback: float = 80.0) -> void:
	var b: Bullet
	if _free.is_empty():
		b = _active.pop_front()
	else:
		b = _free.pop_back()
	b.pos = pos
	b.vel = vel
	b.damage = damage
	b.mask = mask
	b.color = color
	b.radius = radius
	b.pierce = pierce
	b.life = life
	b.knockback = knockback
	b.exclude.clear()
	_active.append(b)


func active_count() -> int:
	return _active.size()


## Some com todos os tiros (troca de onda pelo debug, por exemplo).
func clear() -> void:
	for b in _active:
		_free.append(b)
	_active.clear()
	queue_redraw()


func _physics_process(delta: float) -> void:
	var space := get_world_2d().direct_space_state
	var i := _active.size() - 1
	while i >= 0:
		var b := _active[i]
		b.life -= delta
		var keep := b.life > 0.0
		if keep:
			keep = _step(b, b.vel * delta, space)
		if not keep:
			_active[i] = _active[_active.size() - 1]
			_active.pop_back()
			_free.append(b)
		i -= 1
	queue_redraw()


## Move o tiro; devolve false quando ele acaba.
func _step(b: Bullet, motion: Vector2, space: PhysicsDirectSpaceState2D) -> bool:
	_query.from = b.pos
	_query.to = b.pos + motion
	_query.collision_mask = b.mask
	_query.exclude = b.exclude
	var hit := space.intersect_ray(_query)
	if hit.is_empty():
		b.pos += motion
		return true
	var target: Object = hit.collider
	var point: Vector2 = hit.position
	var dir := b.vel.normalized()
	if target and target.has_method("take_hit"):
		target.take_hit(b.damage, dir * b.knockback, point)
		impact.emit(point, -dir, b.color, target)
		if b.pierce > 0:
			# Atravessa: ignora este alvo daqui em diante e segue no próximo frame.
			b.pierce -= 1
			b.exclude.append(hit.rid)
			b.pos = point + dir
			return true
		return false
	impact.emit(point, hit.normal, b.color, null)
	return false


func _draw() -> void:
	for b in _active:
		var tail := b.vel.normalized() * minf(b.vel.length() * 0.02, 10.0)
		draw_line(b.pos - tail, b.pos, Color(b.color, 0.5), b.radius * 1.4)
		draw_circle(b.pos, b.radius, b.color)
		draw_circle(b.pos, b.radius * 0.5, Color(1, 1, 1, 0.9))
