class_name WaveSpawner
extends Node2D
## Faz as ondas: contagem regressiva, aviso no chão, inimigos surgindo,
## e avisa quando a onda acaba. Quem chama start_countdown() decide o resto
## (por exemplo, a escolha de melhoria entre ondas).

signal countdown_changed(wave: int, seconds_left: int)
signal wave_started(wave: int)
signal wave_cleared(wave: int)
signal enemy_spawned(enemy: Enemy)

@export var wave_set: WaveSet
@export var enemy_scene: PackedScene
## Alvo dos inimigos (o jogador).
@export var target: Node2D
@export var pool: BulletPool
## Onde os inimigos podem surgir.
@export var spawn_area: Rect2 = Rect2(0, 0, 640, 360)
## Onde os inimigos são colocados (vazio: o pai do spawner).
@export var enemies_parent: Node
@export var countdown_time: float = 3.0
## Tempo do aviso no chão antes do inimigo surgir.
@export var warning_time: float = 0.9
@export var min_distance_to_target: float = 110.0

enum Phase { IDLE, COUNTDOWN, SPAWNING }

var wave: int = 0
var phase: Phase = Phase.IDLE

var _countdown: float = 0.0
var _elapsed: float = 0.0
var _queue: Array[Dictionary] = []    # {time, data}
var _markers: Array[Dictionary] = []  # {pos, left, data}
var _time: float = 0.0


func _ready() -> void:
	z_index = -1  # avisos ficam no chão, embaixo de todo mundo


## Começa a contagem para a onda n (padrão: a próxima).
func start_countdown(n: int = -1, time: float = -1.0) -> void:
	wave = n if n > 0 else wave + 1
	_countdown = countdown_time if time < 0.0 else time
	phase = Phase.COUNTDOWN
	countdown_changed.emit(wave, ceili(_countdown))


## Debug: some com tudo e vai para a onda n.
func jump_to(n: int) -> void:
	for e in get_tree().get_nodes_in_group("enemies"):
		e.remove_from_group("enemies")
		e.queue_free()
	_queue.clear()
	_markers.clear()
	start_countdown(n, 1.0)


func alive_count() -> int:
	return get_tree().get_nodes_in_group("enemies").size()


## Inimigos que ainda faltam (vivos + avisos + na fila).
func remaining() -> int:
	return alive_count() + _markers.size() + _queue.size()


func _physics_process(delta: float) -> void:
	_time += delta
	match phase:
		Phase.COUNTDOWN:
			var before := ceili(_countdown)
			_countdown -= delta
			if ceili(_countdown) != before and _countdown > 0.0:
				countdown_changed.emit(wave, ceili(_countdown))
			if _countdown <= 0.0:
				_begin_wave()
		Phase.SPAWNING:
			_elapsed += delta
			while not _queue.is_empty() and _queue[0].time <= _elapsed:
				var item: Dictionary = _queue.pop_front()
				_markers.append({"pos": _free_point(item.data), "left": warning_time, "data": item.data})
			for i in range(_markers.size() - 1, -1, -1):
				_markers[i].left -= delta
				if _markers[i].left <= 0.0:
					_spawn(_markers[i].data, _markers[i].pos)
					_markers.remove_at(i)
			if _queue.is_empty() and _markers.is_empty() and alive_count() == 0:
				phase = Phase.IDLE
				wave_cleared.emit(wave)
	queue_redraw()


func _begin_wave() -> void:
	phase = Phase.SPAWNING
	_elapsed = 0.0
	_queue.clear()
	var data := wave_set.wave(wave)
	var mult := wave_set.count_mult(wave)
	for g in data.groups:
		var count := roundi(g.count * mult)
		for i in count:
			_queue.append({"time": g.start_delay + g.interval * i, "data": g.enemy})
	_queue.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.time < b.time)
	wave_started.emit(wave)


func _spawn(data: EnemyData, pos: Vector2) -> void:
	var e := enemy_scene.instantiate() as Enemy
	e.data = data
	e.target = target
	e.pool = pool
	e.health_mult = wave_set.health_mult(wave)
	e.speed_mult = wave_set.speed_mult(wave)
	e.global_position = pos
	(enemies_parent if enemies_parent else get_parent()).add_child(e)
	enemy_spawned.emit(e)


## Ponto livre (sem parede) e longe do alvo.
func _free_point(data: EnemyData) -> Vector2:
	var space := get_world_2d().direct_space_state
	var shape := CircleShape2D.new()
	shape.radius = data.radius + 2.0
	var q := PhysicsShapeQueryParameters2D.new()
	q.shape = shape
	q.collision_mask = 1
	var p := spawn_area.get_center()
	for attempt in 30:
		p = Vector2(randf_range(spawn_area.position.x, spawn_area.end.x), randf_range(spawn_area.position.y, spawn_area.end.y))
		if is_instance_valid(target) and p.distance_to(target.global_position) < min_distance_to_target:
			continue
		q.transform = Transform2D(0, p)
		if space.intersect_shape(q, 1).is_empty():
			return p
	return p


func _draw() -> void:
	# Aviso no chão: círculo que fecha até o inimigo surgir.
	for m in _markers:
		var k := 1.0 - float(m.left) / warning_time
		var data: EnemyData = m.data
		var r := data.radius + 6.0
		var pos: Vector2 = m.pos
		var pulse := 0.5 + 0.5 * sin(_time * 18.0)
		draw_circle(pos, r, Color(1, 0.2, 0.2, 0.15 + 0.15 * pulse))
		draw_arc(pos, r * (1.6 - 0.6 * k), 0, TAU, 24, Color(1, 0.3, 0.3, 0.9), 1.5)
		var s := r * 0.5
		draw_line(pos + Vector2(-s, -s), pos + Vector2(s, s), Color(1, 0.4, 0.4, 0.8), 2)
		draw_line(pos + Vector2(-s, s), pos + Vector2(s, -s), Color(1, 0.4, 0.4, 0.8), 2)
