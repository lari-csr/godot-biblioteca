class_name Interactable
extends Area2D
## Algo com que o jogador pode interagir (NPC, baú, placa).
## O Interactor do jogador encontra o mais perto e chama interact().

signal interacted(by: Node)

@export var prompt: String = "Interagir"
@export var radius: float = 40.0
@export var enabled: bool = true


func _ready() -> void:
	collision_layer = 1 << 3  # camada 4: interação
	collision_mask = 0
	monitorable = true
	monitoring = false
	var shape := CollisionShape2D.new()
	var c := CircleShape2D.new()
	c.radius = radius
	shape.shape = c
	add_child(shape)


func interact(by: Node) -> void:
	if enabled:
		interacted.emit(by)
