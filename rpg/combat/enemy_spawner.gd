class_name EnemySpawner
extends Node2D
## Mantém `count` inimigos vivos por perto. Recria `respawn_time` segundos depois.

signal spawned(enemy: Enemy)

@export var enemies: Array[EnemyData] = []
@export var min_level: int = 1
@export var max_level: int = 2
@export var count: int = 3
@export var radius: float = 100.0
@export var respawn_time: float = 12.0

var _alive: Array[Enemy] = []
var _timers: Array[float] = []


func _ready() -> void:
	for i in count:
		_spawn.call_deferred()


func _process(delta: float) -> void:
	for i in range(_timers.size() - 1, -1, -1):
		_timers[i] -= delta
		if _timers[i] <= 0.0:
			_timers.remove_at(i)
			_spawn()


func _spawn() -> void:
	if enemies.is_empty():
		return
	var e := Enemy.new()
	e.data = enemies.pick_random()
	e.level = randi_range(min_level, max_level)
	e.position = position + Vector2.from_angle(randf() * TAU) * randf() * radius
	e.wander_radius = radius
	e.died.connect(_on_died)
	get_parent().add_child(e)
	_alive.append(e)
	spawned.emit(e)


func _on_died(e: Enemy) -> void:
	_alive.erase(e)
	_timers.append(respawn_time)
