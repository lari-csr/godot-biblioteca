class_name Player
extends CharacterBody2D
## Jogador visto de cima, com máquina de estados:
## parado, andando, atacando (combo de 3), esquivando, levando dano, caindo,
## bloqueando, usando habilidade e escondido (armário).
## Camada 2 "jogador"; colide com 1 "mundo" e 4 "caixa".
## Precisa das ações: move_left, move_right, move_up, move_down, attack, dodge, interact,
## block, skill_1, skill_2, skill_3, run, crouch, throw.

signal state_changed(state_name: String)
signal health_changed(current: int, maximum: int)
signal inventory_changed(coins: int, keys: int)
## Um golpe acertou algo (a fase usa para hit stop e tremor).
signal hit_landed
## Levou dano (de ataque ou de queda).
signal hurt
signal died
## Golpe do combo começou (0, 1 ou 2).
signal combo_hit(step: int)
## Defendeu um golpe (sem parry).
signal blocked
## Parry: defendeu no instante certo (quem atacou fica atordoado).
signal parried(attacker: Node2D)
## Ação não deu certo ("Sem stamina", "Recarga"...).
signal action_failed(reason: String)

enum State { IDLE, WALK, ATTACK, DODGE, HURT, FALL, BLOCK, SKILL, HIDDEN }
const STATE_NAMES: Array[String] = ["parado", "andando", "atacando", "esquivando", "levando dano", "caindo",
	"bloqueando", "habilidade", "escondido"]

@export_group("Movimento")
@export var max_speed: float = 90.0
@export var acceleration: float = 900.0
@export var friction: float = 1100.0
## Segurando "run": mais rápido e faz barulho.
@export var run_mult: float = 1.5
## Segurando "crouch": mais lento, silencioso e mais difícil de ver.
@export var crouch_mult: float = 0.5

@export_group("Direção")
## Mostra a setinha que indica para onde o jogador olha.
@export var show_facing: bool = true:
	set(value):
		show_facing = value
		if is_node_ready():
			_facing_arrow.visible = value

@export_group("Ataque")
@export var can_attack: bool = true
@export var attack_time: float = 0.22
@export var attack_cooldown: float = 0.1
## Passinho para a frente ao atacar.
@export var attack_lunge: float = 60.0
@export var attack_stamina: float = 12.0

@export_group("Combo")
## Dano de cada golpe do combo (o último é mais forte).
@export var combo_damage: Array[int] = [1, 1, 2]
@export var combo_knockback: Array[float] = [170.0, 170.0, 280.0]
## Tempo depois do golpe em que apertar de novo continua o combo.
@export var combo_window: float = 0.3
## O último golpe dura mais e empurra mais.
@export var finisher_time_mult: float = 1.4

@export_group("Bloqueio")
@export var can_block: bool = true
@export var block_speed_mult: float = 0.4
## Ângulo à frente que o bloqueio cobre.
@export var block_angle: float = 120.0
## Quanto do dano o bloqueio tira (1 = bloqueia golpes de 1 coração).
@export var block_reduction: int = 1
## Stamina gasta por coração de dano bloqueado.
@export var block_stamina: float = 25.0
## Apertar o bloqueio até este tempo antes do golpe = parry.
@export var parry_window: float = 0.18
@export var parry_stun: float = 1.4

@export_group("Esquiva")
@export var can_dodge: bool = true
@export var dodge_speed: float = 230.0
@export var dodge_time: float = 0.2
@export var dodge_cooldown: float = 0.35
@export var dodge_stamina: float = 22.0
## Durante a esquiva passa por cima de buracos.
@export var dodge_over_pits: bool = true

@export_group("Habilidades")
@export var can_use_skills: bool = true
@export var spin_time: float = 0.35
@export var dash_speed: float = 320.0
@export var dash_time: float = 0.22
@export var fireball_scene: PackedScene
@export var fireball_speed: float = 170.0

@export_group("Furtividade")
## Raio do barulho ao correr.
@export var run_noise_radius: float = 95.0
@export var run_noise_interval: float = 0.3
@export var can_throw: bool = true
@export var throw_cooldown: float = 0.8

@export_group("Dano")
## Desligado: nada machuca o jogador.
@export var can_take_damage: bool = true
@export var invincible_time: float = 1.0
@export var knockback_enabled: bool = true
@export var hurt_time: float = 0.18

@export_group("Interagir")
@export var can_interact: bool = true

@export_group("Empurrar")
@export var can_push: bool = true
## Tempo empurrando até a caixa andar.
@export var push_delay: float = 0.2

@export_group("Luz")
## Luz em volta do jogador (a fase liga em salas escuras).
@export var light_on: bool = false:
	set(value):
		light_on = value
		if is_node_ready():
			_light.enabled = value

@export_group("Depuração")
@export var show_state: bool = true:
	set(value):
		show_state = value
		if is_node_ready():
			_state_label.visible = value

var state: State = State.IDLE
var facing: Vector2 = Vector2.DOWN
var coins: int = 0
var keys: int = 0
## Onde volta ao cair num buraco (a fase muda ao trocar de sala).
var respawn_point: Vector2
var running: bool = false
var crouching: bool = false

var _state_time: float = 0.0
var _attack_cd: float = 0.0
var _dodge_cd: float = 0.0
var _iframes: float = 0.0
var _push_time: float = 0.0
var _dodge_dir: Vector2 = Vector2.DOWN
var _focused: Interactable
var _time: float = 0.0
# combo
var _combo: int = 0
var _combo_queued: bool = false
var _combo_timer: float = 0.0
# bloqueio
var _block_time: float = 0.0
var _guard_cd: float = 0.0
var _parry_flash: float = 0.0
# habilidades
var _skill: SkillData
# furtividade
var _noise_t: float = 0.0
var _throw_cd: float = 0.0
var _cover: HidingSpot
var _hide_spot: HidingSpot
var _saved_layers := Vector2i.ZERO

@onready var health: Health = $Health
@onready var stamina: Stamina = $Stamina
@onready var status: StatusEffects = $StatusEffects
@onready var skills: SkillSet = $SkillSet
@onready var _body: Node2D = $Body
@onready var _eyes: Node2D = $Body/Eyes
@onready var _facing_arrow: Node2D = $Facing
@onready var _sword: Hitbox = $Sword
@onready var _slash: Node2D = $Sword/Slash
@onready var _spin_hit: Hitbox = $SpinHit
@onready var _dash_hit: Hitbox = $DashHit
@onready var _hurtbox: Hurtbox = $Hurtbox
@onready var _interact_area: Area2D = $InteractArea
@onready var _light: PointLight2D = $Light
@onready var _state_label: Label = $StateLabel
@onready var _shadow: Node2D = $Shadow
var _fx: Node2D


func _ready() -> void:
	add_to_group("player")
	respawn_point = global_position
	_facing_arrow.visible = show_facing
	_light.enabled = light_on
	_state_label.visible = show_state
	for h in [_sword, _spin_hit, _dash_hit]:
		(h as Hitbox).stop()
		(h as Hitbox).hit_landed.connect(func(_h: Area2D) -> void: hit_landed.emit())
	_slash.visible = false
	_hurtbox.hurt.connect(_on_hurt)
	health.changed.connect(func(c: int, m: int) -> void: health_changed.emit(c, m))
	health.died.connect(func() -> void: died.emit())
	skills.stamina = stamina
	skills.failed.connect(func(_i: int, why: String) -> void:
		action_failed.emit("Sem stamina" if why == "stamina" else "Recarregando"))
	# Desenho de escudo, giro e investida.
	_fx = Node2D.new()
	_fx.name = "Fx"
	_fx.z_index = 1
	_fx.draw.connect(_draw_fx)
	add_child(_fx)
	_set_state(State.IDLE, true)


func _physics_process(delta: float) -> void:
	_time += delta
	_attack_cd = maxf(0.0, _attack_cd - delta)
	_dodge_cd = maxf(0.0, _dodge_cd - delta)
	_iframes = maxf(0.0, _iframes - delta)
	_combo_timer = maxf(0.0, _combo_timer - delta)
	_guard_cd = maxf(0.0, _guard_cd - delta)
	_throw_cd = maxf(0.0, _throw_cd - delta)
	_parry_flash = maxf(0.0, _parry_flash - delta * 4.0)
	_state_time -= delta
	var input := Input.get_vector("move_left", "move_right", "move_up", "move_down")

	# Congelado: não anda nem age.
	if status.is_frozen() and state != State.FALL and state != State.HIDDEN:
		if state == State.ATTACK or state == State.SKILL or state == State.BLOCK:
			_cancel_actions()
			_set_state(State.IDLE)
		velocity = Vector2.ZERO
		move_and_slide()
		_update_visuals()
		return

	running = false
	crouching = false
	match state:
		State.IDLE, State.WALK:
			crouching = Input.is_action_pressed("crouch")
			running = not crouching and input != Vector2.ZERO and Input.is_action_pressed("run")
			_move(input, delta)
			if input != Vector2.ZERO:
				_set_facing(input)
			if can_attack and _attack_cd <= 0.0 and Input.is_action_just_pressed("attack"):
				_start_attack(_combo + 1 if _combo_timer > 0.0 and _combo < combo_damage.size() - 1 else 0)
			elif can_dodge and _dodge_cd <= 0.0 and Input.is_action_just_pressed("dodge"):
				_start_dodge(input)
			elif can_block and Input.is_action_pressed("block"):
				_start_block()
			elif can_use_skills and _skill_pressed() >= 0:
				_use_skill(_skill_pressed())
			elif can_throw and _throw_cd <= 0.0 and Input.is_action_just_pressed("throw"):
				_throw()
			elif can_interact and _focused and Input.is_action_just_pressed("interact"):
				_focused.interact(self)
			else:
				_set_state(State.WALK if input != Vector2.ZERO else State.IDLE)
		State.ATTACK:
			velocity = velocity.move_toward(Vector2.ZERO, friction * delta)
			if Input.is_action_just_pressed("attack") and _combo < combo_damage.size() - 1:
				_combo_queued = true
			if _state_time <= 0.0:
				_end_attack()
		State.DODGE:
			# Começa rápido e freia no fim.
			var k := clampf(_state_time / dodge_time, 0.0, 1.0)
			velocity = _dodge_dir * dodge_speed * (0.4 + 0.6 * k)
			if _state_time <= 0.0:
				_body.modulate = Color.WHITE
				_dodge_cd = dodge_cooldown
				_set_state(State.IDLE)
		State.HURT:
			velocity = velocity.move_toward(Vector2.ZERO, friction * delta)
			if _state_time <= 0.0:
				_set_state(State.IDLE)
		State.BLOCK:
			_block_time += delta
			_move(input, delta, block_speed_mult)
			if not Input.is_action_pressed("block"):
				_set_state(State.IDLE)
		State.SKILL:
			_update_skill(delta)
		State.HIDDEN:
			velocity = Vector2.ZERO
			if Input.is_action_just_pressed("interact") or Input.is_action_just_pressed("dodge"):
				toggle_hide(_hide_spot)
			_update_visuals()
			return
		State.FALL:
			velocity = Vector2.ZERO
			return

	move_and_slide()
	stamina.set_resting(velocity.length() < 5.0 and state != State.BLOCK)
	_make_noise(delta)
	_push_crates(input, delta)
	_update_interact()
	_update_visuals()


func _move(input: Vector2, delta: float, mult: float = 1.0) -> void:
	# get_vector já limita o tamanho a 1: na diagonal não fica mais rápido.
	var speed := max_speed * mult * status.speed_mult()
	if running:
		speed *= run_mult
	elif crouching:
		speed *= crouch_mult
	if input != Vector2.ZERO:
		velocity = velocity.move_toward(input * speed, acceleration * delta)
	else:
		velocity = velocity.move_toward(Vector2.ZERO, friction * delta)


## Guarda a direção arredondada para uma das 8 direções.
func _set_facing(dir: Vector2) -> void:
	facing = Vector2.RIGHT.rotated(snappedf(dir.angle(), PI / 4.0))


func _set_state(new_state: State, force: bool = false) -> void:
	if new_state == state and not force:
		return
	state = new_state
	_state_label.text = STATE_NAMES[state]
	state_changed.emit(STATE_NAMES[state])


func _cancel_actions() -> void:
	for h in [_sword, _spin_hit, _dash_hit]:
		(h as Hitbox).stop()
	_slash.visible = false
	_combo_queued = false


# --- Ataque e combo ---

func _start_attack(step: int) -> void:
	if not stamina.spend(attack_stamina):
		action_failed.emit("Sem stamina")
		_combo = 0
		_combo_timer = 0.0
		return
	_combo = step
	_combo_queued = false
	var last := step == combo_damage.size() - 1
	_set_state(State.ATTACK, true)
	_state_time = attack_time * (finisher_time_mult if last else 1.0)
	velocity = facing * attack_lunge * (1.6 if last else 1.0)
	_sword.damage = combo_damage[step]
	_sword.knockback = combo_knockback[mini(step, combo_knockback.size() - 1)]
	# Golpes alternam o lado; o último é maior.
	_sword.rotation = facing.angle() + (0.25 if step == 1 else 0.0)
	_sword.scale = Vector2(1.35, 1.35) if last else Vector2.ONE
	_sword.start()
	_slash.visible = true
	_slash.scale = Vector2(0.6, 0.6 if step != 1 else -0.6)
	_slash.modulate = Color(1, 0.75, 0.4) if last else Color.WHITE
	var tw := create_tween()
	tw.tween_property(_slash, "scale", Vector2(1, 1 if step != 1 else -1), _state_time * 0.4).set_ease(Tween.EASE_OUT)
	tw.tween_property(_slash, "modulate:a", 0.0, _state_time * 0.6)
	combo_hit.emit(step)


func _end_attack() -> void:
	_sword.stop()
	_slash.visible = false
	var last := _combo >= combo_damage.size() - 1
	if _combo_queued and not last and can_attack:
		_start_attack(_combo + 1)
		return
	_combo_queued = false
	if last:
		_combo = 0
		_combo_timer = 0.0
		_attack_cd = attack_cooldown * 3.0
	else:
		_combo_timer = combo_window
		_attack_cd = attack_cooldown
	_set_state(State.IDLE)


# --- Esquiva ---

func _start_dodge(input: Vector2) -> void:
	if not stamina.spend(dodge_stamina):
		action_failed.emit("Sem stamina")
		_dodge_cd = 0.2
		return
	_dodge_dir = input.normalized() if input != Vector2.ZERO else facing
	_set_state(State.DODGE)
	_state_time = dodge_time
	_body.modulate = Color(1.4, 1.4, 1.6, 0.6)


# --- Bloqueio e parry ---

func _start_block() -> void:
	if stamina.current <= 1.0:
		return
	_block_time = 0.0
	_set_state(State.BLOCK)


## Golpe vindo da frente, dentro do ângulo do bloqueio?
func _in_guard(from: Vector2) -> bool:
	var to := global_position.direction_to(from)
	return absf(facing.angle_to(to)) <= deg_to_rad(block_angle) / 2.0


## Retorna true se o golpe foi bloqueado (total ou em parte).
func _try_block(hitbox: Hitbox) -> bool:
	if state != State.BLOCK or not _in_guard(hitbox.knockback_origin()):
		return false
	var src := hitbox.source()
	if _block_time <= parry_window:
		_parry_flash = 1.0
		_guard_cd = 0.4
		if is_instance_valid(src):
			if src.has_method("stun"):
				src.stun(parry_stun)
			elif src.has_method("destroy"):
				src.destroy()
		parried.emit(src)
		return true
	if _guard_cd > 0.0:
		return true
	_guard_cd = 0.4
	var missing := stamina.drain(block_stamina * hitbox.damage)
	var dmg := hitbox.damage - block_reduction
	if missing > 0.0:
		# Sem stamina: a guarda quebra e o golpe entra inteiro.
		action_failed.emit("Guarda quebrou!")
		dmg = hitbox.damage
	velocity = (global_position - hitbox.knockback_origin()).normalized() * hitbox.knockback * 0.4
	blocked.emit()
	if dmg > 0:
		_set_state(State.IDLE)
		take_damage(dmg, hitbox.knockback_origin(), hitbox.knockback * 0.6)
	return true


# --- Habilidades ---

func _skill_pressed() -> int:
	for i in 3:
		if Input.is_action_just_pressed("skill_%d" % (i + 1)):
			return i
	return -1


func _use_skill(i: int) -> void:
	if not skills.try_use(i):
		return
	_skill = skills.skills[i]
	_set_state(State.SKILL, true)
	match _skill.kind:
		SkillData.Kind.SPIN:
			_state_time = spin_time
			_spin_hit.damage = _skill.damage
			_spin_hit.effect = _skill.effect
			_spin_hit.start()
			velocity = Vector2.ZERO
		SkillData.Kind.DASH:
			_state_time = dash_time
			_dash_hit.damage = _skill.damage
			_dash_hit.effect = _skill.effect
			_dash_hit.start()
			velocity = facing * dash_speed
		SkillData.Kind.FIREBALL:
			_state_time = 0.15
			velocity = Vector2.ZERO
			_shoot_fireball()


func _update_skill(delta: float) -> void:
	match _skill.kind:
		SkillData.Kind.DASH:
			velocity = facing * dash_speed * clampf(_state_time / dash_time + 0.3, 0.0, 1.0)
		_:
			velocity = velocity.move_toward(Vector2.ZERO, friction * delta)
	_fx.queue_redraw()
	if _state_time <= 0.0:
		_spin_hit.stop()
		_dash_hit.stop()
		_set_state(State.IDLE)
		_fx.queue_redraw()


func _shoot_fireball() -> void:
	if not fireball_scene:
		return
	var p := fireball_scene.instantiate() as Node2D
	p.global_position = global_position + Vector2(0, -6) + facing * 10.0
	p.set("direction", facing)
	p.set("speed", fireball_speed)
	var hit := p.get_node_or_null("Hitbox") as Hitbox
	if hit:
		hit.damage = _skill.damage
		hit.effect = _skill.effect
		hit.attacker = self
		hit.hit_landed.connect(func(_h: Area2D) -> void: hit_landed.emit())
	get_parent().add_child(p)


# --- Furtividade ---

func _make_noise(delta: float) -> void:
	if not running:
		_noise_t = 0.0
		return
	_noise_t -= delta
	if _noise_t <= 0.0:
		_noise_t = run_noise_interval
		NoiseEvent.make(get_parent(), global_position, run_noise_radius, 0.35)


func _throw() -> void:
	_throw_cd = throw_cooldown
	var s := ThrownStone.new()
	s.direction = facing
	s.position = global_position + facing * 6.0
	get_parent().add_child(s)


func is_crouching() -> bool:
	return crouching


## Escondido: no armário, ou na moita sem correr nem atacar.
func is_hidden() -> bool:
	if state == State.HIDDEN:
		return true
	return _cover != null and not running and state != State.ATTACK and state != State.SKILL


## A moita avisa quando o jogador entra e sai.
func set_cover(spot: HidingSpot, inside: bool) -> void:
	if inside:
		_cover = spot
	elif _cover == spot:
		_cover = null


## O armário chama: entra se está fora, sai se está dentro.
func toggle_hide(spot: HidingSpot) -> void:
	if state == State.HIDDEN:
		_set_state(State.IDLE)
		global_position = spot.exit_point()
		collision_layer = _saved_layers.x
		collision_mask = _saved_layers.y
		spot.set_occupied(false)
		_hide_spot = null
		_iframes = 0.3
	elif state == State.IDLE or state == State.WALK:
		_focused_off()
		_hide_spot = spot
		spot.set_occupied(true)
		_saved_layers = Vector2i(collision_layer, collision_mask)
		collision_layer = 0
		collision_mask = 0
		velocity = Vector2.ZERO
		global_position = spot.global_position + Vector2(0, -2)
		_set_state(State.HIDDEN)


# --- Status ---

func apply_status(effect: StatusEffectData) -> void:
	if can_take_damage and state != State.DODGE and state != State.HIDDEN:
		status.apply(effect)


# --- Dano ---

func _on_hurt(hitbox: Hitbox) -> void:
	if _try_block(hitbox):
		return
	if not _vulnerable():
		return
	take_damage(hitbox.damage, hitbox.knockback_origin(), hitbox.knockback)
	if hitbox.effect:
		apply_status(hitbox.effect)


## Também serve para dano que não vem de Hitbox (ex.: queda).
func take_damage(amount: int, from: Vector2, force: float) -> void:
	if not _vulnerable():
		return
	if state == State.ATTACK or state == State.SKILL:
		_cancel_actions()
	health.damage(amount)
	hurt.emit()
	_iframes = invincible_time
	if health.is_dead():
		return
	if knockback_enabled:
		velocity = (global_position - from).normalized() * force
	else:
		velocity = Vector2.ZERO
	_set_state(State.HURT)
	_state_time = hurt_time


func _vulnerable() -> bool:
	var dashing := state == State.SKILL and _skill and _skill.kind == SkillData.Kind.DASH
	return can_take_damage and _iframes <= 0.0 and state != State.DODGE and state != State.FALL \
		and state != State.HIDDEN and not dashing


## Renasce no ponto de volta com a vida cheia (a fase chama ao morrer).
func respawn() -> void:
	if state == State.HIDDEN and _hide_spot:
		toggle_hide(_hide_spot)
	_cancel_actions()
	global_position = respawn_point
	velocity = Vector2.ZERO
	health.reset()
	stamina.refill()
	status.clear()
	_iframes = invincible_time
	_body.modulate = Color.WHITE
	_set_state(State.IDLE)


# --- Buraco ---

## Chamado pelo buraco. Cai, perde 1 coração e volta ao início da sala.
func fall_into_pit() -> void:
	var dashing := state == State.SKILL and _skill and _skill.kind == SkillData.Kind.DASH
	if state == State.FALL or state == State.HIDDEN or (dodge_over_pits and (state == State.DODGE or dashing)):
		return
	if state == State.ATTACK:
		_end_attack()
	_cancel_actions()
	_set_state(State.FALL)
	velocity = Vector2.ZERO
	_focused_off()
	var tw := create_tween()
	tw.tween_property(_body, "scale", Vector2(0.1, 0.1), 0.35).set_ease(Tween.EASE_IN)
	tw.parallel().tween_property(_body, "rotation", 4.0, 0.35)
	await tw.finished
	_body.scale = Vector2.ONE
	_body.rotation = 0.0
	_body.modulate = Color.WHITE
	global_position = respawn_point
	_set_state(State.IDLE)
	if can_take_damage:
		_iframes = 0.0
		take_damage(1, global_position, 0.0)


# --- Coletar e chaves ---

func collect(item: ItemData) -> bool:
	match item.kind:
		ItemData.Kind.COIN:
			coins += item.amount
		ItemData.Kind.KEY:
			keys += item.amount
		ItemData.Kind.HEART:
			health.heal(item.amount)
	inventory_changed.emit(coins, keys)
	return true


func use_key() -> bool:
	if keys <= 0:
		return false
	keys -= 1
	inventory_changed.emit(coins, keys)
	return true


# --- Empurrar caixas ---

func _push_crates(input: Vector2, delta: float) -> void:
	var pushing := false
	if can_push and input != Vector2.ZERO and (state == State.IDLE or state == State.WALK):
		for i in get_slide_collision_count():
			var col := get_slide_collision(i)
			var body := col.get_collider()
			if not body or not body.has_method("push"):
				continue
			var dir := _cardinal(-col.get_normal())
			if dir.dot(input) > 0.7:
				pushing = true
				_push_time += delta
				if _push_time >= push_delay:
					_push_time = 0.0
					body.push(dir)
				break
	if not pushing:
		_push_time = 0.0


func _cardinal(v: Vector2) -> Vector2:
	if absf(v.x) > absf(v.y):
		return Vector2(signf(v.x), 0)
	return Vector2(0, signf(v.y))


# --- Interagir ---

func _update_interact() -> void:
	var best: Interactable = null
	if can_interact and (state == State.IDLE or state == State.WALK):
		var best_d := INF
		var probe := global_position + facing * 8.0
		for area in _interact_area.get_overlapping_areas():
			var it := area as Interactable
			if it and it.enabled:
				var d := it.global_position.distance_squared_to(probe)
				if d < best_d:
					best_d = d
					best = it
	if best != _focused:
		_focused_off()
		_focused = best
		if best:
			best.set_focused(true)


func _focused_off() -> void:
	if is_instance_valid(_focused):
		_focused.set_focused(false)
	_focused = null


# --- Visual ---

func _update_visuals() -> void:
	_facing_arrow.rotation = facing.angle()
	_eyes.position = Vector2(facing.x * 1.5, minf(facing.y, 0.5) * 1.5)
	_eyes.visible = facing.y > -0.5
	_hurtbox.invincible = not _vulnerable() and state != State.BLOCK
	if state == State.HIDDEN:
		_body.visible = false
		_shadow.visible = false
		_facing_arrow.visible = false
		return
	_shadow.visible = true
	_facing_arrow.visible = show_facing
	# Agachado: mais baixo. Na moita: meio transparente.
	_body.scale = Vector2(1.1, 0.78) if crouching else Vector2.ONE
	if state != State.DODGE:
		_body.modulate.a = 0.55 if is_hidden() else 1.0
	# Pisca enquanto está invencível depois de levar dano.
	if _iframes > 0.0 and state != State.DODGE:
		_body.visible = fmod(_time, 0.12) < 0.07
	else:
		_body.visible = true
	_fx.queue_redraw()


func _draw_fx() -> void:
	var c := Vector2(0, -6)
	if state == State.BLOCK or _parry_flash > 0.0:
		# Escudo: arco na frente.
		var col := Color(0.6, 0.85, 1.0, 0.9).lerp(Color(1, 1, 0.6), _parry_flash)
		var a := facing.angle()
		var half := deg_to_rad(block_angle) / 2.0
		_fx.draw_arc(c, 11.0 + _parry_flash * 4.0, a - half, a + half, 12, col, 2.0 + _parry_flash * 2.0)
	if state == State.SKILL and _skill:
		match _skill.kind:
			SkillData.Kind.SPIN:
				var k := 1.0 - clampf(_state_time / spin_time, 0.0, 1.0)
				var start := k * TAU * 2.0
				_fx.draw_arc(c, 20.0, start, start + PI * 1.3, 16, Color(_skill.color, 0.9), 3.0)
				_fx.draw_arc(c, 16.0, start + PI, start + PI * 2.0, 12, Color(_skill.color, 0.5), 2.0)
			SkillData.Kind.DASH:
				for i in 3:
					_fx.draw_circle(c - facing * (8.0 + i * 7.0), 5.0 - i, Color(_skill.color, 0.4 - i * 0.1))
