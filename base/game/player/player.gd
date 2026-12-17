extends CharacterBody2D
## Jogador de plataforma: anda, pula (com coyote time e buffer) e leva dano.

signal hurt_taken
signal jumped

@export var speed := 260.0
@export var acceleration := 2000.0
@export var jump_velocity := -620.0
@export var gravity := 1400.0
@export var coyote_time := 0.1 ## Tempo para ainda pular depois de sair da borda.
@export var jump_buffer := 0.1 ## Aperto de pulo antecipado antes de tocar o chão.
@export var invincible_time := 1.0

var _coyote := 0.0
var _buffer := 0.0
var _invincible := 0.0

@onready var _body: Polygon2D = $Body


func _physics_process(delta: float) -> void:
	_invincible = maxf(_invincible - delta, 0.0)
	_body.visible = _invincible <= 0.0 or int(_invincible * 15) % 2 == 0 # pisca

	if is_on_floor():
		_coyote = coyote_time
	else:
		_coyote -= delta
		velocity.y += gravity * delta

	_buffer -= delta
	if Input.is_action_just_pressed("jump"):
		_buffer = jump_buffer
	if _buffer > 0.0 and _coyote > 0.0:
		velocity.y = jump_velocity
		_buffer = 0.0
		_coyote = 0.0
		jumped.emit()
	# Soltar o pulo cedo = pulo mais baixo.
	if Input.is_action_just_released("jump") and velocity.y < 0.0:
		velocity.y *= 0.5

	var dir := Input.get_axis("move_left", "move_right")
	velocity.x = move_toward(velocity.x, dir * speed, acceleration * delta)
	if dir != 0.0:
		_body.scale.x = signf(dir)
	move_and_slide()


func hurt() -> void:
	if _invincible > 0.0:
		return
	_invincible = invincible_time
	hurt_taken.emit()


## Teleporta e zera a velocidade (respawn/carregar).
func teleport(pos: Vector2) -> void:
	global_position = pos
	velocity = Vector2.ZERO
