class_name Tower
extends Node2D
## Torre: escolhe alvo, gira a cabeça, atira. O suporte fortalece as vizinhas.
## Quem cria passa data e projectile_parent. Avisa ao atirar.

signal fired(tower: Tower)
signal projectile_spawned(p: Projectile)

enum Targeting { FIRST, LAST, STRONGEST, NEAREST }
const TARGETING_NAMES: Array[String] = ["Primeiro", "Último", "Mais forte", "Mais perto"]

@export var data: TowerData
@export var targeting: Targeting = Targeting.FIRST
## Onde os projéteis são criados (o mapa).
@export var projectile_parent: Node
@export var enemy_group: StringName = &"enemies"
@export var tower_group: StringName = &"towers"
## Tamanho do quadrado da base.
@export var base_size: float = 40.0

var level := 1
var cell := Vector2i.ZERO
var show_range := false
## Bônus vindos de torres de suporte.
var buff_damage := 0.0
var buff_rate := 0.0
## Estatísticas para o painel.
var total_damage := 0.0
var kills := 0

var target: Enemy
var _angle := -PI / 2.0
var _cooldown := 0.0
var _anim := 0.0
var _beam_on := false


func _ready() -> void:
	add_to_group(tower_group)
	z_index = 2


func damage() -> float:
	return data.damage_at(level) * (1.0 + buff_damage)


func rate() -> float:
	return data.rate_at(level) * (1.0 + buff_rate)


func attack_range() -> float:
	return data.range_at(level)


func is_support() -> bool:
	return data.kind == TowerData.Kind.SUPPORT


func can_upgrade() -> bool:
	return level < data.max_level()


func upgrade() -> void:
	if can_upgrade():
		level += 1
		queue_redraw()


## Dinheiro de volta ao vender (ratio = parte do que foi gasto).
func sell_value(ratio: float) -> int:
	return int(round(data.total_spent(level) * ratio))


func cycle_targeting() -> void:
	targeting = ((targeting + 1) % Targeting.size()) as Targeting


## Recalcula o bônus de suporte (chame depois de construir, melhorar ou vender).
static func refresh_support(towers: Array[Node]) -> void:
	for t: Tower in towers:
		t.buff_damage = 0.0
		t.buff_rate = 0.0
	for s: Tower in towers:
		if not s.is_support() or s.is_queued_for_deletion():
			continue
		for t: Tower in towers:
			if t == s or t.is_support() or t.is_queued_for_deletion():
				continue
			if t.global_position.distance_to(s.global_position) <= s.attack_range():
				# não acumula: fica o melhor suporte
				t.buff_damage = maxf(t.buff_damage, s.data.support_damage_at(s.level))
				t.buff_rate = maxf(t.buff_rate, s.data.support_rate_at(s.level))
	for t: Tower in towers:
		t.queue_redraw()


func _process(delta: float) -> void:
	_anim += delta
	_cooldown -= delta
	if is_support():
		queue_redraw()
		return
	target = _pick_target()
	_beam_on = false
	if target:
		var want := (target.global_position - global_position).angle()
		var step := deg_to_rad(data.turn_speed) * delta
		_angle = rotate_toward(_angle, want, step)
		var aligned := absf(angle_difference(_angle, want)) < 0.3
		if aligned:
			if data.kind == TowerData.Kind.LASER:
				_beam(delta)
			elif _cooldown <= 0.0:
				_fire()
				_cooldown = 1.0 / rate()
	queue_redraw()


func _can_hit(e: Enemy) -> bool:
	return e.is_targetable() and (data.hits_air or not e.data.flying) \
		and e.global_position.distance_to(global_position) <= attack_range()


func _pick_target() -> Enemy:
	var best: Enemy = null
	var best_score := INF
	for n in get_tree().get_nodes_in_group(enemy_group):
		var e := n as Enemy
		if e == null or not _can_hit(e):
			continue
		var score := 0.0
		match targeting:
			Targeting.FIRST:
				score = e.remaining()
			Targeting.LAST:
				score = -e.remaining()
			Targeting.STRONGEST:
				score = -e.hp
			Targeting.NEAREST:
				score = e.global_position.distance_squared_to(global_position)
		if score < best_score:
			best_score = score
			best = e
	return best


func muzzle() -> Vector2:
	return global_position + Vector2.from_angle(_angle) * 18.0


func _fire() -> void:
	var p := Projectile.new()
	p.tower = self
	p.target = target
	p.damage = damage()
	p.damage_type = data.damage_type
	p.speed = data.projectile_speed
	p.splash_radius = data.splash_radius
	p.hits_air = data.hits_air
	p.slow_amount = data.slow_amount
	p.slow_time = data.slow_time
	p.burn_dps = data.burn_dps
	p.burn_time = data.burn_time
	p.color = data.color
	p.radius = 6.0 if data.kind == TowerData.Kind.CANNON else 3.5
	p.enemy_group = enemy_group
	(projectile_parent if projectile_parent else get_parent()).add_child(p)
	p.global_position = muzzle()
	fired.emit(self)
	projectile_spawned.emit(p)


## Laser: dano contínuo enquanto mira no alvo.
func _beam(delta: float) -> void:
	_beam_on = true
	var real := target.take_damage(damage() * delta, data.damage_type)
	add_result(real, not target.is_alive())
	if target.is_alive() and data.burn_dps > 0.0:
		target.apply_burn(data.burn_dps * (1.0 + buff_damage), data.burn_time)


## Projéteis avisam o dano que causaram.
func add_result(dmg: float, killed: bool) -> void:
	total_damage += dmg
	if killed:
		kills += 1


func _draw() -> void:
	var h := base_size / 2.0
	if show_range:
		var col := data.color
		draw_circle(Vector2.ZERO, attack_range(), Color(col.r, col.g, col.b, 0.12))
		draw_arc(Vector2.ZERO, attack_range(), 0, TAU, 64, Color(col.r, col.g, col.b, 0.7), 2.0)
	draw_rect(Rect2(-h, -h, base_size, base_size), Color(0.22, 0.24, 0.3))
	draw_rect(Rect2(-h, -h, base_size, base_size), Color(0.12, 0.13, 0.17), false, 2.0)
	# bônus de suporte: borda dourada
	if buff_damage > 0.0 or buff_rate > 0.0:
		draw_rect(Rect2(-h + 2, -h + 2, base_size - 4, base_size - 4), Color(1, 0.85, 0.3, 0.8), false, 2.0)
	# nível: pontinhos
	for i in level:
		draw_circle(Vector2(-h + 6 + i * 7, h - 6), 2.5, Color(1, 0.85, 0.3))
	if is_support():
		var pulse := fmod(_anim, 1.5) / 1.5
		draw_arc(Vector2.ZERO, lerpf(10.0, attack_range(), pulse), 0, TAU, 48,
			Color(data.color.r, data.color.g, data.color.b, 0.5 * (1.0 - pulse)), 2.0)
	if _beam_on and is_instance_valid(target):
		var to := to_local(target.global_position) + (Vector2(0, -10) if target.data.flying else Vector2.ZERO)
		var from := to_local(muzzle())
		var w := 3.0 + sin(_anim * 40.0) * 1.0
		draw_line(from, to, Color(data.color.r, data.color.g, data.color.b, 0.5), w + 4.0)
		draw_line(from, to, Color(1, 1, 1, 0.9), w * 0.5)
		draw_circle(to, 5.0, Color(1, 1, 1, 0.8))
	var head_scale := 1.0 + (level - 1) * 0.12
	draw_head(self, data.kind, Vector2.ZERO, _angle, head_scale, data.color)


## Cabeça da torre por tipo (também usada nos ícones).
static func draw_head(ci: CanvasItem, kind: TowerData.Kind, at: Vector2, angle: float, s: float, c: Color) -> void:
	var dark := c.darkened(0.45)
	dark.a = c.a
	ci.draw_set_transform(at, angle, Vector2(s, s))
	match kind:
		TowerData.Kind.BULLET:
			ci.draw_rect(Rect2(4, -5, 14, 3), dark)
			ci.draw_rect(Rect2(4, 2, 14, 3), dark)
			ci.draw_circle(Vector2.ZERO, 9, c)
			ci.draw_circle(Vector2.ZERO, 4, dark)
		TowerData.Kind.CANNON:
			ci.draw_rect(Rect2(2, -5, 16, 10), dark)
			ci.draw_circle(Vector2.ZERO, 12, c)
			ci.draw_circle(Vector2(-3, -3), 4, c.lightened(0.3))
		TowerData.Kind.FROST:
			ci.draw_rect(Rect2(4, -2, 12, 4), dark)
			ci.draw_colored_polygon(PackedVector2Array([Vector2(12, 0), Vector2(0, -11), Vector2(-10, 0), Vector2(0, 11)]), c)
			ci.draw_colored_polygon(PackedVector2Array([Vector2(5, 0), Vector2(0, -5), Vector2(-4, 0), Vector2(0, 5)]), Color(1, 1, 1, c.a))
		TowerData.Kind.LASER:
			ci.draw_rect(Rect2(0, -2, 20, 4), dark)
			ci.draw_colored_polygon(PackedVector2Array([Vector2(10, 0), Vector2(-8, -10), Vector2(-8, 10)]), c)
			ci.draw_circle(Vector2(20, 0), 3, Color(1, 1, 1, c.a))
		TowerData.Kind.SUPPORT:
			ci.draw_set_transform(at, 0.0, Vector2(s, s))
			ci.draw_rect(Rect2(-3, -11, 6, 22), c)
			ci.draw_rect(Rect2(-11, -3, 22, 6), c)
			ci.draw_circle(Vector2.ZERO, 5, Color(1, 1, 1, c.a))
	ci.draw_set_transform(Vector2.ZERO)
