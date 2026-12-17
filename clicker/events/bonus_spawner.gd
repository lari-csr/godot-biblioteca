class_name BonusSpawner
extends Control
## Faz aparecer um bônus (BonusItem) em lugar aleatório de tempos em tempos.
## Ocupa a tela toda, mas não bloqueia cliques (só a estrela é clicável).

signal spawned(item: BonusItem)
signal collected(kind: BonusKind, at: Vector2)
signal missed(kind: BonusKind)

@export var kinds: Array[BonusKind] = []
@export var min_interval: float = 40.0
@export var max_interval: float = 100.0
## Segundos que a estrela fica na tela.
@export var lifetime: float = 12.0
## Distância mínima das bordas.
@export var margin: float = 70.0
@export var enabled: bool = true

var _timer: float = 0.0
var _current: BonusItem


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_FULL_RECT)
	_timer = randf_range(min_interval, max_interval)


func _process(delta: float) -> void:
	if not enabled or is_instance_valid(_current):
		return
	_timer -= delta
	if _timer <= 0.0:
		spawn_now()


func time_to_next() -> float:
	return _timer


func spawn_now() -> void:
	if kinds.is_empty() or is_instance_valid(_current):
		return
	_timer = randf_range(min_interval, max_interval)
	var item := BonusItem.new()
	item.kind = _pick()
	item.lifetime = lifetime
	var area := size - Vector2(72, 72) - Vector2(margin, margin) * 2.0
	item.position = Vector2(margin, margin) + Vector2(randf() * area.x, randf() * area.y)
	item.collected.connect(func(it: BonusItem) -> void:
		collected.emit(it.kind, it.global_position + it.size / 2.0))
	item.expired.connect(func(it: BonusItem) -> void: missed.emit(it.kind))
	add_child(item)
	_current = item
	spawned.emit(item)


func _pick() -> BonusKind:
	var total := 0.0
	for k in kinds:
		total += k.weight
	var r := randf() * total
	for k in kinds:
		r -= k.weight
		if r <= 0.0:
			return k
	return kinds.back()
