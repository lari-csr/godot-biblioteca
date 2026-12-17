class_name Enemy
extends Node2D
## Inimigo que segue uma rota (lista de pontos). Tem vida, lentidão e queimadura.
## Quem cria dá a rota com set_route() e ouve died / reached_end.

signal died(enemy: Enemy)
signal reached_end(enemy: Enemy)
## Dano somado em pouco tempo (para mostrar números sem poluir).
signal damaged(enemy: Enemy, amount: float, type: EnemyData.DamageType)

@export var data: EnemyData
@export var group: StringName = &"enemies"
## Mostra os números a cada X segundos no máximo.
@export var number_interval: float = 0.2

var hp: float
var max_hp: float
var points := PackedVector2Array()
var _index := 0
var _suffix := PackedFloat32Array()   # distância do ponto i até o fim
var _wait := 0.0
var _dead := false
var _facing := 0.0
var _hit_flash := 0.0

# efeitos
var slow_amount := 0.0
var slow_time := 0.0
var burn_dps := 0.0
var burn_time := 0.0

var _num_sum := 0.0
var _num_timer := 0.0
var _num_type := EnemyData.DamageType.PHYSICAL


## hp_mult vem da onda.
func setup(d: EnemyData, hp_mult: float = 1.0, start_delay: float = 0.0) -> void:
	data = d
	max_hp = d.max_hp * hp_mult
	hp = max_hp
	_wait = start_delay


func _ready() -> void:
	add_to_group(group)
	z_index = 5 if data.flying else 1


## Rota em posições locais do mapa.
## from_start: começa no primeiro ponto. Senão, só anda até ele (troca de rota no meio).
func set_route(new_points: PackedVector2Array, from_start: bool = true) -> void:
	points = new_points
	_suffix.resize(points.size())
	var acc := 0.0
	for i in range(points.size() - 1, -1, -1):
		_suffix[i] = acc
		if i > 0:
			acc += points[i].distance_to(points[i - 1])
	_index = 0
	if from_start and not points.is_empty():
		position = points[0]


## Mesma rota e mesmo ponto de outro inimigo (ao se dividir).
func copy_route(other: Enemy) -> void:
	points = other.points
	_suffix = other._suffix
	_index = other._index
	position = other.position


## Distância que falta até a base (para mirar no "primeiro").
func remaining() -> float:
	if points.is_empty():
		return 0.0
	var i := mini(_index, points.size() - 1)
	return position.distance_to(points[i]) + _suffix[i]


func is_alive() -> bool:
	return not _dead and is_inside_tree()


## Pode ser alvo (vivo e já entrou no mapa).
func is_targetable() -> bool:
	return is_alive() and _wait <= 0.0


## Ponto para onde está indo agora.
func next_point() -> Vector2:
	return points[mini(_index, points.size() - 1)] if not points.is_empty() else position


func speed() -> float:
	return data.speed * (1.0 - slow_amount * (1.0 - data.slow_resist))


func _process(delta: float) -> void:
	if _dead:
		return
	_effects(delta)
	if _dead:
		return
	if _wait > 0.0:
		_wait -= delta
		visible = false
		return
	visible = true
	var step := speed() * delta
	while step > 0.0 and _index < points.size():
		var to := points[_index]
		var d := position.distance_to(to)
		if d > 0.01:
			_facing = lerp_angle(_facing, (to - position).angle(), minf(1.0, delta * 12.0))
		if d <= step:
			position = to
			step -= d
			_index += 1
		else:
			position += (to - position) / d * step
			step = 0.0
	if _index >= points.size():
		_dead = true
		reached_end.emit(self)
		queue_free()
		return
	queue_redraw()


func _effects(delta: float) -> void:
	if slow_time > 0.0:
		slow_time -= delta
		if slow_time <= 0.0:
			slow_amount = 0.0
	if burn_time > 0.0:
		burn_time -= delta
		take_damage(burn_dps * delta, EnemyData.DamageType.FIRE)
	if _hit_flash > 0.0:
		_hit_flash -= delta * 5.0
	if _num_timer > 0.0:
		_num_timer -= delta
		if _num_timer <= 0.0 and _num_sum > 0.0:
			_flush_number()


## Aplica o dano com a resistência. Retorna o dano que entrou.
func take_damage(amount: float, type: EnemyData.DamageType) -> float:
	if _dead or amount <= 0.0:
		return 0.0
	var real := amount * data.damage_mult(type)
	hp -= real
	_num_sum += real
	_num_type = type
	if type != EnemyData.DamageType.FIRE:
		_hit_flash = 1.0
	if _num_timer <= 0.0:
		_flush_number()
	if hp <= 0.0:
		_dead = true
		if _num_sum > 0.0:
			_flush_number()
		died.emit(self)
		queue_free()
	return real


func _flush_number() -> void:
	damaged.emit(self, _num_sum, _num_type)
	_num_sum = 0.0
	_num_timer = number_interval


## Lentidão: amount 0.4 = 40% mais lento. Fica a mais forte.
func apply_slow(amount: float, time: float) -> void:
	if amount >= slow_amount or slow_time <= 0.0:
		slow_amount = amount
	slow_time = maxf(slow_time, time)


## Queimadura: dano por segundo. Fica a mais forte.
func apply_burn(dps: float, time: float) -> void:
	burn_dps = maxf(burn_dps if burn_time > 0.0 else 0.0, dps)
	burn_time = maxf(burn_time, time)


func _draw() -> void:
	var r := data.size
	var lift := Vector2(0, -10) if data.flying else Vector2.ZERO
	# sombra
	draw_set_transform(Vector2(0, r * 0.6))
	draw_circle(Vector2.ZERO, r * (0.7 if data.flying else 0.9), Color(0, 0, 0, 0.25))
	# corpo virado para onde anda
	var tint := Color.WHITE
	if slow_time > 0.0:
		tint = Color(0.6, 0.85, 1.3)
	if burn_time > 0.0 and int(Time.get_ticks_msec() / 120) % 2 == 0:
		tint = Color(1.4, 0.8, 0.5)
	if _hit_flash > 0.0:
		tint = tint.lerp(Color(3, 3, 3), _hit_flash * 0.5)
	draw_set_transform(lift, _facing if data.shape != EnemyData.Shape.CROWN else 0.0)
	EnemyData.draw_body(self, data, Vector2.ZERO, r, tint)
	draw_set_transform(Vector2.ZERO)
	# gelo / fogo
	if slow_time > 0.0:
		draw_arc(lift, r + 3, 0, TAU, 20, Color(0.6, 0.9, 1, 0.8), 2.0)
	if burn_time > 0.0:
		var f := float(Time.get_ticks_msec() % 300) / 300.0
		draw_circle(lift + Vector2(r * 0.4, -r - 2 - f * 6), 3.0 * (1.0 - f) + 1, Color(1, 0.55, 0.1))
	# barra de vida
	if hp < max_hp:
		var w := maxf(24.0, r * 2.2)
		var top := lift + Vector2(-w / 2.0, -r - 10)
		draw_rect(Rect2(top, Vector2(w, 5)), Color(0, 0, 0, 0.7))
		var frac := clampf(hp / max_hp, 0.0, 1.0)
		var col := Color(0.35, 0.95, 0.4).lerp(Color(1, 0.3, 0.25), 1.0 - frac)
		draw_rect(Rect2(top + Vector2(1, 1), Vector2((w - 2) * frac, 3)), col)
