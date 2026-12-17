extends CharacterBody2D
## Inimigo que anda e vira na parede ou na beirada.
## Pular em cima derrota (e chama bounce no jogador); encostar de lado chama die().
## A origem fica nos pés.

signal defeated

@export var speed := 60.0
@export var gravity := 1400.0
@export_enum("Esquerda:-1", "Direita:1") var start_direction := -1
@export var turn_at_ledges := true ## Desligado: só vira na parede (cai das beiradas).
@export var stomp_bounce := 520.0 ## Velocidade do pulo do jogador ao pisar.
@export var stomp_height := 8.0 ## Pisão vale se os pés do jogador estiverem acima disso (a partir da origem).

var _dir := -1.0
var _dead := false
var _time := 0.0

@onready var _visual: Node2D = $Visual
@onready var _ledge: RayCast2D = $LedgeCheck
@onready var _hitbox: Area2D = $Hitbox


func _ready() -> void:
	_dir = -1.0 if start_direction < 0 else 1.0
	_hitbox.body_entered.connect(_on_hitbox_body_entered)
	_face()


func _physics_process(delta: float) -> void:
	if _dead:
		return
	velocity.y = minf(velocity.y + gravity * delta, 800.0)
	velocity.x = _dir * speed
	move_and_slide()
	if is_on_wall():
		_turn()
	elif turn_at_ledges and is_on_floor() and not _ledge.is_colliding():
		_turn()
	_time += delta
	_visual.position.y = -absf(sin(_time * 10.0)) * 2.0 # passinho


func _turn() -> void:
	_dir = -_dir
	_face()


func _face() -> void:
	_visual.scale.x = _dir
	_ledge.position.x = _dir * 12.0
	_ledge.force_raycast_update()


func _on_hitbox_body_entered(body: Node2D) -> void:
	if _dead:
		return
	var vel: Vector2 = body.get("velocity") if "velocity" in body else Vector2.ZERO
	if vel.y > 0.0 and body.global_position.y < global_position.y - stomp_height:
		_defeat()
		if body.has_method("bounce"):
			body.call("bounce", stomp_bounce, true)
	elif body.has_method("die"):
		body.call("die")


func _defeat() -> void:
	_dead = true
	$CollisionShape2D.set_deferred("disabled", true)
	_hitbox.set_deferred("monitoring", false)
	defeated.emit()
	var tw := create_tween()
	tw.tween_property(_visual, "scale", Vector2(1.5 * _dir, 0.3), 0.1)
	tw.tween_property(_visual, "modulate:a", 0.0, 0.3)
	tw.tween_callback(queue_free)
