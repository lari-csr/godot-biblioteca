class_name NavRebaker
extends Node
## Refaz a malha de navegação em outra thread quando o cenário muda
## (porta abriu/fechou, caixa parou). Junta vários pedidos em um só.
## A malha usa o grupo `source_group` (NavigationMesh.source_group_name):
## chão, paredes, folhas das portas e o NavigationObstacle3D das caixas.

signal rebaked

@export var region: NavigationRegion3D
## Espera mínima entre duas refeitas (segundos).
@export var min_interval := 0.5
## Corpos neste grupo pedem refeita quando param (dormem) ou somem.
@export var watch_group := &"navigation_source"
@export var bake_on_ready := true
## Espera antes da primeira refeita (o CSG monta a colisão depois do _ready).
@export var ready_delay := 0.25

var bakes := 0  ## quantas vezes refez (teste e debug)

var _wait := -1.0  ## < 0: nada pedido
var _cooldown := 0.0
var _backup: NavigationMesh  ## malha de antes, caso a nova saia vazia


func _ready() -> void:
	if region == null:
		push_warning("NavRebaker sem region")
		return
	region.bake_finished.connect(_on_bake_finished)
	get_tree().node_added.connect(_watch)
	for n in get_tree().get_nodes_in_group(watch_group):
		_watch(n)
	if bake_on_ready:
		request(ready_delay)


## Pede uma refeita; `delay` espera algo terminar de mexer (porta girando).
func request(delay := 0.0) -> void:
	_wait = maxf(_wait, delay) if _wait >= 0.0 else delay


func _physics_process(delta: float) -> void:
	_cooldown -= delta
	if _wait < 0.0:
		return
	_wait -= delta
	if _wait <= 0.0 and _cooldown <= 0.0 and not region.is_baking():
		_wait = -1.0
		_cooldown = min_interval
		_backup = region.navigation_mesh.duplicate()
		region.bake_navigation_mesh(true)  # true = em outra thread


func _watch(n: Node) -> void:
	if n is RigidBody3D and n.is_in_group(watch_group) and not n.has_meta(&"nav_watched"):
		var rb := n as RigidBody3D
		rb.set_meta(&"nav_watched", true)
		rb.sleeping_state_changed.connect(_on_sleep.bind(rb))
		rb.tree_exiting.connect(_on_body_gone)


func _on_sleep(rb: RigidBody3D) -> void:
	if rb.sleeping:
		request()


func _on_body_gone() -> void:
	if is_inside_tree() and not is_queued_for_deletion():
		request(0.05)


func _on_bake_finished() -> void:
	if region.navigation_mesh.get_polygon_count() == 0 and _backup and _backup.get_polygon_count() > 0:
		# Saiu vazia (cenário ainda montando): volta a anterior e tenta de novo.
		region.navigation_mesh = _backup
		request(ready_delay)
		return
	bakes += 1
	rebaked.emit()
