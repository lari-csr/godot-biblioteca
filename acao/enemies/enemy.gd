class_name Enemy
extends CharacterBody2D
## Inimigo da arena. O comportamento, a vida e o visual vêm de data (EnemyData).
## Camada 3 "inimigo"; colide com 1 "mundo" e 3 "inimigo" e ainda se afasta
## dos vizinhos (não se empilham). Quem atira usa o Gun filho e o BulletPool.

signal damaged(enemy: Enemy, amount: int, point: Vector2)
signal died(enemy: Enemy)
signal exploded(enemy: Enemy, radius: float)

@export var data: EnemyData
@export var target: Node2D
@export var pool: BulletPool
## Multiplicadores da dificuldade (a onda preenche).
@export var health_mult: float = 1.0
@export var speed_mult: float = 1.0
## Força para se afastar dos outros inimigos.
@export var separation: float = 90.0

var _fuse: float = -1.0
var _strafe: float = 1.0
var _strafe_time: float = 0.0
var _dead: bool = false
var _time: float = 0.0

@onready var health: Health = $Health
@onready var gun: Gun = $Gun
@onready var _body: Polygon2D = $Body
@onready var _hit_flash: HitFlash = $HitFlash
@onready var _shape: CollisionShape2D = $Shape


func _ready() -> void:
	add_to_group("enemies")
	health.max_health = maxi(1, roundi(data.max_health * health_mult))
	health.reset()
	health.died.connect(_die)
	var circle := CircleShape2D.new()
	circle.radius = data.radius
	_shape.shape = circle
	_body.polygon = _shape_points(data.radius, data.sides)
	_body.color = data.color
	$Outline.polygon = _shape_points(data.radius + 1.0, data.sides)
	$Shadow.scale = Vector2.ONE * data.radius / 7.0
	if data.weapon:
		gun.pool = pool
		gun.ammo_enabled = false
		gun.hit_mask = 1 | 2  # paredes e jogador
		gun.set_weapons([data.weapon] as Array[WeaponData])
	_strafe = 1.0 if randf() < 0.5 else -1.0


func _shape_points(r: float, sides: int) -> PackedVector2Array:
	var n := sides if sides >= 3 else 16
	var pts := PackedVector2Array()
	for i in n:
		var a := -PI / 2.0 + TAU * i / n
		pts.append(Vector2(cos(a), sin(a)) * r)
	return pts


func _physics_process(delta: float) -> void:
	if _dead:
		return
	_time += delta
	var desired := Vector2.ZERO
	var to := Vector2.ZERO
	if is_instance_valid(target):
		to = target.global_position - global_position
	var dist := to.length()
	var dir := to / dist if dist > 0.0 else Vector2.ZERO
	var speed := data.speed * speed_mult

	match data.behavior:
		EnemyData.Behavior.CHASE:
			desired = dir * speed
		EnemyData.Behavior.KEEP_DISTANCE:
			desired = _keep_distance(dir, dist, speed, delta)
			if dist < data.preferred_distance * 1.6 and _can_see(target.global_position):
				gun.try_fire(dir)
		EnemyData.Behavior.KAMIKAZE:
			if _fuse >= 0.0:
				_fuse -= delta
				desired = Vector2.ZERO
				_body.scale = Vector2.ONE * (1.0 + 0.25 * absf(sin(_time * 30.0)))
				_hit_flash.flash()
				if _fuse <= 0.0:
					_explode()
					return
			else:
				desired = dir * speed
				if dist < data.trigger_distance:
					_fuse = data.fuse_time

	desired += _separation_force()
	velocity = velocity.move_toward(desired, data.acceleration * delta)
	move_and_slide()
	if dir != Vector2.ZERO and data.sides >= 3:
		_body.rotation = lerp_angle(_body.rotation, dir.angle() + PI / 2.0, 8.0 * delta)
		$Outline.rotation = _body.rotation
	# Encostou no jogador: dano de contato (o jogador cuida da invencibilidade).
	if data.contact_damage > 0 and is_instance_valid(target) and dist < data.radius + 6.0 and target.has_method("take_hit"):
		target.take_hit(data.contact_damage, dir * 220.0, global_position)


func _keep_distance(dir: Vector2, dist: float, speed: float, delta: float) -> Vector2:
	_strafe_time -= delta
	if _strafe_time <= 0.0:
		_strafe_time = randf_range(1.0, 2.5)
		_strafe = -_strafe
	if dist > data.preferred_distance + 25.0:
		return dir * speed
	if dist < data.preferred_distance - 25.0:
		return -dir * speed
	# Na distância certa: anda de lado.
	return dir.orthogonal() * _strafe * speed * 0.6


## Empurra para longe dos inimigos vizinhos.
func _separation_force() -> Vector2:
	var push := Vector2.ZERO
	for other in get_tree().get_nodes_in_group("enemies"):
		if other == self:
			continue
		var e := other as Enemy
		var away := global_position - e.global_position
		var min_d := data.radius + e.data.radius + 3.0
		var d := away.length()
		if d < min_d:
			# No mesmo ponto: cada um foge para um lado fixo (pelo id).
			var dir := away / d if d > 0.01 else Vector2.RIGHT.rotated(float(get_instance_id() % 628) / 100.0)
			push += dir * (min_d - d) / min_d
	return push * separation


func _can_see(point: Vector2) -> bool:
	var q := PhysicsRayQueryParameters2D.create(global_position, point, 1)
	return get_world_2d().direct_space_state.intersect_ray(q).is_empty()


# --- Dano ---

## Chamado pelo BulletPool (e por explosões).
func take_hit(damage: int, impulse: Vector2, point: Vector2 = Vector2.ZERO) -> void:
	if _dead:
		return
	velocity += impulse * (1.0 - data.knockback_resistance)
	_hit_flash.flash()
	damaged.emit(self, damage, point if point != Vector2.ZERO else global_position)
	health.damage(damage)


func _explode() -> void:
	exploded.emit(self, data.explosion_radius)
	if is_instance_valid(target) and target.global_position.distance_to(global_position) < data.explosion_radius \
			and target.has_method("take_hit"):
		var away := global_position.direction_to(target.global_position)
		target.take_hit(data.explosion_damage, away * 300.0, global_position)
	_die()


func _die() -> void:
	if _dead:
		return
	_dead = true
	died.emit(self)
	queue_free()
