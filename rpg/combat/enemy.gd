class_name Enemy
extends CharacterBody2D
## Inimigo simples: anda perto de casa, persegue o jogador e ataca de perto.
## O alvo precisa do método receive_hit(dano, status). Ao morrer emite `died`.

signal died(enemy: Enemy)
signal hurt(enemy: Enemy, amount: float)

@export var data: EnemyData
@export var level: int = 1
@export var target_group: StringName = &"player"
## Distância máxima de casa ao passear.
@export var wander_radius: float = 90.0

var stats: CharacterStats
var status: StatusEffects
var home: Vector2
var _target: Node2D
var _cooldown: float = 0.0
var _wander_to: Vector2
var _wander_wait: float = 0.0
var _flash: float = 0.0
var _t: float = 0.0
var _knock: Vector2 = Vector2.ZERO
var _dead: bool = false


func _ready() -> void:
	add_to_group(&"enemies")
	collision_layer = 1 << 2  # camada 3: inimigos
	collision_mask = 1        # mundo
	var shape := CollisionShape2D.new()
	var c := CircleShape2D.new()
	c.radius = data.size
	shape.shape = c
	add_child(shape)
	stats = CharacterStats.new()
	stats.base = data.stats
	stats.level = level
	add_child(stats)
	status = StatusEffects.new()
	status.stats = stats
	add_child(status)
	stats.died.connect(_die)
	status.ticked.connect(func(e: StatusEffectData, d: float) -> void:
		DamageNumber.spawn(get_parent(), global_position, str(int(d)), e.color))
	home = position
	_wander_to = home
	_t = randf() * 5.0


## Golpe do jogador. Devolve o dano causado.
func receive_hit(raw: float, effect: StatusEffectData = null, from: Vector2 = Vector2.INF) -> float:
	if _dead:
		return 0.0
	var dmg := stats.take_hit(raw)
	if dmg <= 0.0:
		DamageNumber.spawn(get_parent(), global_position, "errou", Color(0.8, 0.8, 0.8))
		return 0.0
	DamageNumber.spawn(get_parent(), global_position, str(int(dmg)), Color(1, 0.9, 0.4))
	_flash = 0.15
	if from != Vector2.INF:
		_knock = (global_position - from).normalized() * 220.0
	if effect and not _dead:
		status.apply(effect)
	hurt.emit(self, dmg)
	return dmg


func _physics_process(delta: float) -> void:
	if _dead:
		return
	_t += delta
	_cooldown -= delta
	_flash -= delta
	_find_target()
	var dir := Vector2.ZERO
	if _target:
		var to := _target.global_position - global_position
		if to.length() > data.attack_range * 0.8:
			dir = to.normalized()
		if to.length() <= data.attack_range and _cooldown <= 0.0:
			_attack()
	else:
		_wander_wait -= delta
		if _wander_wait <= 0.0:
			_wander_to = home + Vector2.from_angle(randf() * TAU) * randf() * wander_radius
			_wander_wait = randf_range(1.5, 3.5)
		var to := _wander_to - position
		if to.length() > 6.0:
			dir = to.normalized() * 0.5
	velocity = dir * data.speed * stats.speed_mult() + _knock
	_knock = _knock.move_toward(Vector2.ZERO, 900.0 * delta)
	move_and_slide()
	queue_redraw()


func _find_target() -> void:
	_target = null
	for n in get_tree().get_nodes_in_group(target_group):
		var p := n as Node2D
		var lost := wander_radius * 3.0
		if p and p.global_position.distance_to(global_position) < data.aggro_radius \
				and home.distance_to(p.global_position) < lost:
			_target = p
			return


func _attack() -> void:
	_cooldown = data.attack_cooldown
	var effect: StatusEffectData = data.hit_status if randf() < data.hit_status_chance else null
	if _target.has_method("receive_hit"):
		_target.call("receive_hit", stats.get_stat(Stat.FORCA) * data.attack_mult * randf_range(0.85, 1.15), effect)
	var tw := create_tween()
	var d := (_target.global_position - global_position).normalized() * 8.0
	tw.tween_property(self, "position", position + d, 0.06)
	tw.tween_property(self, "position", position, 0.1)


func _die() -> void:
	if _dead:
		return
	_dead = true
	collision_layer = 0
	died.emit(self)
	var tw := create_tween()
	tw.tween_property(self, "modulate:a", 0.0, 0.35)
	tw.tween_callback(queue_free)


func _draw() -> void:
	var col := data.color if _flash <= 0.0 else Color.WHITE
	var s := data.size
	draw_circle(Vector2(0, s * 0.8), s * 0.9, Color(0, 0, 0, 0.25))
	match data.look:
		EnemyData.Look.SLIME:
			var sq := 1.0 + sin(_t * 6.0) * 0.08
			draw_set_transform(Vector2(0, s * 0.2), 0.0, Vector2(1.0 * sq, 0.8 / sq))
			draw_circle(Vector2.ZERO, s, col)
			draw_set_transform(Vector2.ZERO)
			draw_circle(Vector2(-s * 0.35, -s * 0.1), s * 0.15, Color.BLACK)
			draw_circle(Vector2(s * 0.35, -s * 0.1), s * 0.15, Color.BLACK)
		EnemyData.Look.BEAST:
			draw_circle(Vector2.ZERO, s, col)
			draw_colored_polygon(PackedVector2Array([Vector2(-s * 0.8, -s * 0.5), Vector2(-s * 0.5, -s * 1.2),
				Vector2(-s * 0.2, -s * 0.7)]), col.darkened(0.2))
			draw_colored_polygon(PackedVector2Array([Vector2(s * 0.8, -s * 0.5), Vector2(s * 0.5, -s * 1.2),
				Vector2(s * 0.2, -s * 0.7)]), col.darkened(0.2))
			draw_circle(Vector2(-s * 0.35, -s * 0.15), s * 0.13, Color(1, 0.9, 0.3))
			draw_circle(Vector2(s * 0.35, -s * 0.15), s * 0.13, Color(1, 0.9, 0.3))
		EnemyData.Look.SPIDER:
			for i in 4:
				var a := 0.4 + i * 0.35
				var wig := sin(_t * 10.0 + i) * 0.1
				draw_line(Vector2.ZERO, Vector2.from_angle(a + wig) * s * 1.6, col.darkened(0.3), 2.0)
				draw_line(Vector2.ZERO, Vector2.from_angle(PI - a - wig) * s * 1.6, col.darkened(0.3), 2.0)
			draw_circle(Vector2.ZERO, s * 0.85, col)
			for i in 4:
				draw_circle(Vector2(-s * 0.3 + i * s * 0.2, -s * 0.3), s * 0.08, Color(1, 0.2, 0.2))
	# vida, nível e status
	var w := s * 2.4
	var ratio := stats.hp / stats.max_hp() if stats else 1.0
	draw_rect(Rect2(-w / 2.0, -s - 14, w, 5), Color(0, 0, 0, 0.6))
	draw_rect(Rect2(-w / 2.0, -s - 14, w * ratio, 5), Color(0.9, 0.25, 0.25))
	var font := ThemeDB.fallback_font
	draw_string_outline(font, Vector2(-w / 2.0, -s - 18), "Nv %d" % level, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, 3, Color.BLACK)
	draw_string(font, Vector2(-w / 2.0, -s - 18), "Nv %d" % level, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color.WHITE)
	if status:
		for i in status.active.size():
			var e: StatusEffectData = status.active[i].effect
			draw_circle(Vector2(w / 2.0 + 6, -s - 12 + i * 9), 4.0, e.color)
