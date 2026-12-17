extends CharacterBody2D
## Inimigo parado que atira no jogador quando o vê. Pisca antes do tiro.
## Pular em cima derrota (e chama bounce no jogador); encostar de lado chama die().
## A origem fica nos pés.

signal fired(projectile: Node2D)
signal defeated

@export var target: Node2D  ## quem ele mira (o jogador)
@export var projectile_scene: PackedScene
@export var sight_range := 360.0
@export var max_height_diff := 160.0  ## não atira em quem está muito acima/abaixo
@export var aim_at_target := false  ## false: só atira na horizontal; true: mira direto
@export var fire_interval := 1.6
@export var windup := 0.45  ## pisca esse tempo antes de atirar
@export var projectile_speed := 230.0
@export var gravity := 1400.0
@export var stomp_bounce := 520.0
@export var stomp_height := 14.0 ## Pisão vale se os pés vierem de cima desta altura (a partir da origem).
@export_flags_2d_physics var sight_mask := 1  ## o que bloqueia a visão

var _dead := false
var _timer := 1.0
var _facing := -1.0

@onready var _visual: Node2D = $Visual
@onready var _hitbox: Area2D = $Hitbox
@onready var _muzzle: Marker2D = $Visual/Muzzle


func _ready() -> void:
	_hitbox.body_entered.connect(_on_hitbox_body_entered)


func _physics_process(delta: float) -> void:
	if _dead:
		return
	velocity.y = minf(velocity.y + gravity * delta, 800.0)
	velocity.x = 0.0
	move_and_slide()
	if not can_see_target():
		_timer = maxf(_timer, windup + 0.2)  # ao avistar, ainda dá tempo de reagir
		_visual.modulate = Color.WHITE
		return
	_facing = signf(target.global_position.x - global_position.x)
	_visual.scale.x = -_facing  # o desenho olha para a esquerda
	_timer -= delta
	var warn := _timer <= windup and fmod(_timer, 0.12) < 0.06
	_visual.modulate = Color(2, 2, 2) if warn else Color.WHITE
	if _timer <= 0.0:
		_fire()
		_timer = fire_interval


func can_see_target() -> bool:
	if target == null or not is_instance_valid(target):
		return false
	if target.has_method("is_dead") and target.call("is_dead"):
		return false
	var to := target.global_position - global_position
	if absf(to.x) > sight_range or absf(to.y) > max_height_diff:
		return false
	var eye := global_position + Vector2(0, -24)  # topo do corpo (não depende do lado do cano)
	var q := PhysicsRayQueryParameters2D.create(eye, target.global_position + Vector2(0, -16), sight_mask)
	return get_world_2d().direct_space_state.intersect_ray(q).is_empty()


func _fire() -> void:
	if projectile_scene == null:
		return
	var p := projectile_scene.instantiate() as Node2D
	var dir := Vector2(_facing, 0.0)
	if aim_at_target:
		dir = (target.global_position + Vector2(0, -16) - _muzzle.global_position).normalized()
	p.set("direction", dir)
	p.set("speed", projectile_speed)
	get_parent().add_child(p)
	p.global_position = _muzzle.global_position
	fired.emit(p)


func _on_hitbox_body_entered(body: Node2D) -> void:
	if _dead:
		return
	var vel: Vector2 = body.get("velocity") if "velocity" in body else Vector2.ZERO
	# onde os pés estavam 2 quadros atrás (o sinal chega depois do contato)
	var feet := body.global_position.y - vel.y * 2.0 / Engine.physics_ticks_per_second
	if vel.y > 0.0 and feet < global_position.y - stomp_height:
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
	tw.tween_property(_visual, "scale", Vector2(1.5, 0.3), 0.1)
	tw.tween_property(_visual, "modulate:a", 0.0, 0.3)
	tw.tween_callback(queue_free)
