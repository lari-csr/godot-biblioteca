class_name StageDirector
extends Node
## Lê o StageScript e solta as formações na hora certa.
## Cria o Path2D de cada formação no ponto de entrada e um inimigo a cada `delay`.
## No `boss_time` avisa `boss_reached` (a fase cria o chefe).

signal enemy_spawned(enemy: EnemyShip)
signal boss_reached(scene: PackedScene)

@export var stage: StageScript
@export var playfield: Playfield
@export var enemy_scene: PackedScene
## Onde ficam os inimigos e os caminhos (filhos do Playfield).
@export var enemies_parent: Node2D
@export var paths_parent: Node2D
@export var pool: ShotPool
@export var target: Node2D
## Velocidade do chão (as torretas descem junto). Ligue à camada do chão.
@export var ground_speed := 45.0
## Distância acima da tela onde as formações começam.
@export var entry_margin := 24.0
@export var running := true

var time := 0.0
var boss_started := false
var _next_event := 0
var _pending: Array = []  # [hora, evento, índice, caminho]


func _physics_process(delta: float) -> void:
	if not running or stage == null:
		return
	time += delta
	while _next_event < stage.events.size() and stage.events[_next_event].time <= time:
		_start_event(stage.events[_next_event])
		_next_event += 1
	_spawn_pending()
	if not boss_started and time >= stage.boss_time:
		boss_started = true
		boss_reached.emit(stage.boss_scene)


## Fração da fase até o chefe (0 a 1), para a barra de progresso.
func progress() -> float:
	return clampf(time / maxf(stage.boss_time, 0.01), 0.0, 1.0)


## Debug: pula direto para o chefe (some com os inimigos e caminhos).
func skip_to_boss() -> void:
	if boss_started:
		return
	_pending.clear()
	_next_event = stage.events.size()
	for e in enemies_parent.get_children():
		e.queue_free()
	for p in paths_parent.get_children():
		p.queue_free()
	time = stage.boss_time


func _start_event(ev: StageEvent) -> void:
	var f := ev.formation
	if f == null or f.enemy == null:
		return
	var entry := Vector2(ev.across * playfield.size.x, -entry_margin)
	var path: Path2D = null
	if f.path:
		path = f.path.instantiate() as Path2D
		path.position = entry
		if ev.mirror:
			path.scale.x = -1.0
		path.add_to_group(&"shmup_path")
		# O caminho some quando o último inimigo dele sair.
		path.set_meta(&"users", f.count)
		paths_parent.add_child(path)
	for i in f.count:
		_pending.append([time + f.delay * i, ev, i, path])


func _spawn_pending() -> void:
	var i := 0
	while i < _pending.size():
		var p: Array = _pending[i]
		if p[0] > time:
			i += 1
			continue
		_pending.remove_at(i)
		_spawn(p[1], p[2], p[3])


func _spawn(ev: StageEvent, index: int, path: Path2D) -> void:
	if path != null and not is_instance_valid(path):
		return
	var f := ev.formation
	var e := enemy_scene.instantiate() as EnemyShip
	e.data = f.enemy
	e.target = target
	e.pool = pool
	e.bounds = playfield.rect()
	e.ground_speed = ground_speed
	var step := f.offset_step
	if ev.mirror:
		step.x = -step.x
	# Centraliza a formação no ponto de entrada.
	e.path_offset = step * (index - (f.count - 1) / 2.0)
	e.path = path
	if path == null:
		e.position = Vector2(ev.across * playfield.size.x, -entry_margin) + e.path_offset
	if index == f.count - 1 and ev.drop:
		e.drop_override = ev.drop
	if path:
		e.tree_exited.connect(_release_path.bind(path))
	enemies_parent.add_child(e)
	enemy_spawned.emit(e)


func _release_path(path: Path2D) -> void:
	if not is_instance_valid(path):
		return
	var users := int(path.get_meta(&"users", 1)) - 1
	path.set_meta(&"users", users)
	if users <= 0 and not path.is_queued_for_deletion():
		path.queue_free()
