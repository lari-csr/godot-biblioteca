class_name Player
extends CharacterBody2D
## Jogador do tiro em arena: anda em 8 direções, mira com o mouse ou com o
## analógico direito, atira segurando, dá dash e pega moedas e power-ups.
## Camada 2 "jogador"; colide com 1 "mundo".
## Ações: move_*, aim_*, shoot, dash, reload, next_weapon, prev_weapon, weapon_1..4.

signal hurt
signal died
signal health_changed(current: int, maximum: int)
signal coins_changed(coins: int)
## Algum power-up começou ou acabou.
signal powerups_changed
signal dashed
signal collected(item: PickupData)

@export_group("Movimento")
@export var max_speed: float = 120.0
@export var acceleration: float = 1100.0
@export var friction: float = 1300.0

@export_group("Dash")
@export var can_dash: bool = true
@export var dash_speed: float = 400.0
@export var dash_time: float = 0.14
@export var dash_cooldown: float = 0.5

@export_group("Dano")
@export var can_take_damage: bool = true
@export var invincible_time: float = 0.9
@export var knockback_enabled: bool = true

@export_group("Mira")
## Distância do cursor quando mira com o analógico.
@export var stick_cursor_distance: float = 70.0
## Abaixo disto o analógico direito não mira.
@export var stick_deadzone: float = 0.35

@export_group("Coleta")
## Moedas mais perto que isso são puxadas para o jogador.
@export var magnet_radius: float = 60.0

@export_group("Power-ups")
@export var speed_power_mult: float = 1.5

## Ponto do mundo para onde está mirando (cursor e câmera usam).
var aim_point: Vector2
var aim_dir: Vector2 = Vector2.RIGHT
## true quando a última mira veio do controle.
var using_pad: bool = false
var coins: int = 0
## Melhorias.
var speed_mult: float = 1.0
## Power-ups ativos: nome -> segundos restantes ("speed", "triple").
var powerups: Dictionary = {}

var _dashing: float = 0.0
var _dash_cd: float = 0.0
var _dash_dir: Vector2 = Vector2.RIGHT
var _iframes: float = 0.0
var _time: float = 0.0
var _dead: bool = false

@onready var health: Health = $Health
@onready var gun: Gun = $Barrel/Gun
@onready var _body: Node2D = $Body
@onready var _barrel: Node2D = $Barrel


func _ready() -> void:
	add_to_group("player")
	aim_point = global_position + Vector2.RIGHT * 40.0
	health.changed.connect(func(c: int, m: int) -> void: health_changed.emit(c, m))
	gun.fired.connect(_on_fired)


func _physics_process(delta: float) -> void:
	if _dead:
		return
	_time += delta
	_dash_cd = maxf(0.0, _dash_cd - delta)
	_iframes = maxf(0.0, _iframes - delta)
	_update_powerups(delta)
	_update_aim()

	var input := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	if _dashing > 0.0:
		_dashing -= delta
		velocity = _dash_dir * dash_speed
		if _dashing <= 0.0:
			velocity = _dash_dir * max_speed * speed_mult
	else:
		var top := max_speed * speed_mult * (speed_power_mult if powerups.has("speed") else 1.0)
		if input != Vector2.ZERO:
			velocity = velocity.move_toward(input * top, acceleration * delta)
		else:
			velocity = velocity.move_toward(Vector2.ZERO, friction * delta)
		if can_dash and _dash_cd <= 0.0 and Input.is_action_just_pressed("dash"):
			_dash_dir = input.normalized() if input != Vector2.ZERO else aim_dir
			_dashing = dash_time
			_dash_cd = dash_cooldown
			dashed.emit()
		if Input.is_action_pressed("shoot"):
			gun.try_fire(aim_dir)
		if Input.is_action_just_pressed("reload"):
			gun.reload()
	move_and_slide()
	_update_visuals()


func _unhandled_input(event: InputEvent) -> void:
	if _dead:
		return
	if event is InputEventMouseMotion:
		using_pad = false
	# Troca de arma por evento: a roda do mouse aperta e solta no mesmo frame.
	if event.is_action_pressed("next_weapon"):
		gun.next(1)
	elif event.is_action_pressed("prev_weapon"):
		gun.next(-1)
	for i in 4:
		if event.is_action_pressed("weapon_%d" % (i + 1)):
			gun.select(i)


func _update_aim() -> void:
	var stick := Input.get_vector("aim_left", "aim_right", "aim_up", "aim_down")
	if stick.length() > stick_deadzone:
		using_pad = true
		aim_dir = stick.normalized()
	if using_pad:
		aim_point = global_position + aim_dir * stick_cursor_distance
	else:
		aim_point = get_global_mouse_position()
		var to := aim_point - global_position
		if to.length() > 2.0:
			aim_dir = to.normalized()


func is_dashing() -> bool:
	return _dashing > 0.0


# --- Dano ---

## Chamado por tiros, contato e explosões.
func take_hit(damage: int, impulse: Vector2, _point: Vector2 = Vector2.ZERO) -> void:
	if _dead or not can_take_damage or _dashing > 0.0 or _iframes > 0.0:
		return
	health.damage(damage)
	_iframes = invincible_time
	if knockback_enabled:
		velocity += impulse
	hurt.emit()
	if health.is_dead():
		_dead = true
		_body.modulate = Color(1, 1, 1, 0.3)
		died.emit()


## Volta à vida (reiniciar sem recarregar a cena).
func revive() -> void:
	_dead = false
	health.reset()
	_iframes = invincible_time
	_body.modulate = Color.WHITE


# --- Coleta, power-ups e melhorias ---

func collect(item: PickupData) -> void:
	collected.emit(item)
	match item.kind:
		PickupData.Kind.COIN:
			coins += item.amount
			coins_changed.emit(coins)
		PickupData.Kind.HEAL:
			health.heal(item.amount)
		PickupData.Kind.SPEED:
			powerups["speed"] = item.duration
			powerups_changed.emit()
		PickupData.Kind.TRIPLE:
			powerups["triple"] = item.duration
			gun.triple_shot = true
			powerups_changed.emit()


func _update_powerups(delta: float) -> void:
	for k: String in powerups.keys():
		powerups[k] -= delta
		if powerups[k] <= 0.0:
			powerups.erase(k)
			if k == "triple":
				gun.triple_shot = false
			powerups_changed.emit()


func apply_upgrade(up: UpgradeData) -> void:
	match up.kind:
		UpgradeData.Kind.DAMAGE:
			gun.damage_mult += up.amount
		UpgradeData.Kind.SPEED:
			speed_mult += up.amount
		UpgradeData.Kind.MAX_HEALTH:
			health.max_health += int(up.amount)
			health.heal(int(up.amount))
			health_changed.emit(health.current, health.max_health)


# --- Visual ---

func _on_fired(weapon: WeaponData, direction: Vector2) -> void:
	velocity -= direction * weapon.recoil
	# Cano recua um pouco a cada tiro.
	_barrel.position = -direction * 1.5


func _update_visuals() -> void:
	_barrel.rotation = aim_dir.angle()
	_barrel.position = _barrel.position.move_toward(Vector2.ZERO, 0.5)
	_barrel.z_index = -1 if aim_dir.y < -0.3 else 0
	if _dashing > 0.0:
		_body.modulate = Color(1.5, 1.5, 2.0, 0.6)
		_body.visible = true
	elif _iframes > 0.0:
		_body.modulate = Color.WHITE
		_body.visible = fmod(_time, 0.12) < 0.07
	else:
		_body.modulate = Color.WHITE
		_body.visible = true
