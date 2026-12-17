class_name EnemyShip
extends Node2D
## Inimigo. Um script para todos os tipos; os dados vêm de EnemyShipData.
## Anda pelo `path` (um Path2D) lendo a curva; torreta desce com o chão.
## Alvo dos tiros do jogador: grupo "shmup_enemy" (hit_radius, can_be_hit, take_hit).

signal killed(enemy: EnemyShip)
signal damaged(enemy: EnemyShip, point: Vector2)
## Saiu da tela sem morrer.
signal left(enemy: EnemyShip)

@export var data: EnemyShipData
@export var target: Node2D
@export var pool: ShotPool
## Área do jogo; fora dela (com margem) ele some.
@export var bounds := Rect2(0, 0, 288, 360)
@export var margin := 40.0
## Caminho a seguir (o mesmo Path2D serve para a formação toda).
@export var path: Path2D
## Deslocamento deste inimigo em relação ao caminho (formação lado a lado).
@export var path_offset := Vector2.ZERO
## Velocidade do chão (para TURRET).
@export var ground_speed := 45.0
## Item que sobrescreve o `drop` dos dados (o último da formação, por exemplo).
@export var drop_override: PowerItemData

@onready var body: Polygon2D = $Body
@onready var barrel: Polygon2D = $Body/Barrel
@onready var emitter: PatternEmitter = $Emitter
@onready var flash: FlashOnHit = $Flash

var hp := 1
var hit_radius := 9.0
var dead := false
var _dist := 0.0
var _vel := Vector2.ZERO
var _stopped_t := -1.0  # -1 = ainda não parou
var _entered := false


func _ready() -> void:
	hp = data.hp
	hit_radius = data.hit_radius
	_build_body()
	emitter.patterns = data.patterns
	emitter.pool = pool
	emitter.target = target
	emitter.active = false
	_vel = Vector2(0, data.speed)
	if path:
		position = _path_point(0.0)


func _build_body() -> void:
	var pts := PackedVector2Array()
	for i in data.sides:
		# Ponta para baixo (para a frente do inimigo).
		pts.append(Vector2.from_angle(PI / 2.0 + TAU * i / data.sides) * data.size)
	body.polygon = pts
	body.color = data.color
	($Body/Core as Polygon2D).polygon = _scaled(pts, 0.45)
	barrel.visible = data.behavior == EnemyShipData.Behavior.TURRET or data.face_player
	if data.behavior == EnemyShipData.Behavior.TURRET:
		body.rotation = 0.0


func _scaled(pts: PackedVector2Array, k: float) -> PackedVector2Array:
	var out := PackedVector2Array()
	for p in pts:
		out.append(p * k)
	return out


func _path_point(d: float) -> Vector2:
	var local := path.curve.sample_baked(d)
	return (get_parent() as Node2D).to_local(path.to_global(local)) + path_offset


func _physics_process(delta: float) -> void:
	if dead:
		return
	match data.behavior:
		EnemyShipData.Behavior.TURRET:
			position.y += ground_speed * delta
		_:
			_follow_path(delta)
	_aim_visual()
	_update_firing()
	_check_contact()
	if not _entered and bounds.has_point(position):
		_entered = true
	if _entered and not bounds.grow(margin).has_point(position):
		left.emit(self)
		queue_free()


func _follow_path(delta: float) -> void:
	var length := path.curve.get_baked_length() if path else 0.0
	if _dist < length:
		var before := position
		_dist += data.speed * delta
		position = _path_point(minf(_dist, length))
		if delta > 0.0 and position != before:
			_vel = (position - before) / delta  # guarda a direção para seguir depois
		return
	if data.behavior == EnemyShipData.Behavior.STOP:
		if _stopped_t < 0.0:
			_stopped_t = 0.0
		_stopped_t += delta
		if _stopped_t < data.stop_time:
			return
		_vel = _vel.move_toward(Vector2.from_angle(deg_to_rad(data.exit_angle_deg)) * data.exit_speed, 120.0 * delta)
	position += _vel * delta


func is_stopped() -> bool:
	return _stopped_t >= 0.0 and _stopped_t < data.stop_time


func _aim_visual() -> void:
	if not is_instance_valid(target):
		return
	var to := (_target_pos() - position).angle() - PI / 2.0
	if data.behavior == EnemyShipData.Behavior.TURRET:
		barrel.rotation = to
	elif data.face_player:
		body.rotation = lerp_angle(body.rotation, to, 0.15)


func _update_firing() -> void:
	var k := (position.y - bounds.position.y) / bounds.size.y
	var ok := k >= data.fire_from and k <= data.fire_until
	if data.fire_only_stopped:
		ok = ok and is_stopped()
	emitter.active = ok


func _check_contact() -> void:
	if not data.contact_kills or not is_instance_valid(target) or not target.call(&"can_be_hit"):
		return
	var r := hit_radius + float(target.get(&"hit_radius"))
	if position.distance_to(_target_pos()) <= r:
		target.call(&"take_hit", 1, _target_pos())


## Posição do alvo no mesmo espaço deste inimigo.
func _target_pos() -> Vector2:
	return (get_parent() as Node2D).to_local(target.global_position)


func can_be_hit() -> bool:
	return not dead and bounds.has_point(position)


func take_hit(damage: int, point: Vector2) -> void:
	if dead:
		return
	hp -= damage
	flash.flash()
	damaged.emit(self, point)
	if hp <= 0:
		dead = true
		emitter.active = false
		killed.emit(self)
		queue_free()


func drop_item() -> PowerItemData:
	return drop_override if drop_override else data.drop
