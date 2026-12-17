class_name Interactor
extends Area2D
## Fica no jogador. Acha o Interactable mais perto e mostra o aviso.
## Chame try_interact() ao apertar o botão.

signal target_changed(target: Interactable)

@export var radius: float = 30.0

var target: Interactable


func _ready() -> void:
	collision_layer = 0
	collision_mask = 1 << 3  # camada 4: interação
	var shape := CollisionShape2D.new()
	var c := CircleShape2D.new()
	c.radius = radius
	shape.shape = c
	add_child(shape)


func _physics_process(_delta: float) -> void:
	var best: Interactable = null
	var best_d := INF
	for a in get_overlapping_areas():
		if a is Interactable and (a as Interactable).enabled:
			var d := global_position.distance_squared_to(a.global_position)
			if d < best_d:
				best_d = d
				best = a
	if best != target:
		target = best
		target_changed.emit(target)


func try_interact() -> bool:
	if target and is_instance_valid(target):
		target.interact(get_parent())
		return true
	return false
