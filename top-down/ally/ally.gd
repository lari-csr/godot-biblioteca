class_name Ally
extends CharacterBody2D
## Aliado: segue o jogador e ataca o inimigo mais perto (que ele consiga ver).
## Anda pelo NavigationAgent2D. Se travar, desliza pela parede e refaz o caminho;
## sem caminho, desiste do inimigo ou espera no ponto mais perto do jogador.
## Ao perder a vida, desmaia e levanta depois.
## Camada 8 "aliado"; colide com 1 "mundo" e 4 "caixa". Ataque na camada 5.

signal recruited
signal knocked_out

enum State { WAIT, FOLLOW, FIGHT, ATTACK, DOWN }
const STATE_NAMES: Array[String] = ["esperando", "segue", "luta", "ataca", "desmaiado"]

## Começa esperando: chega perto para ele vir junto.
@export var starts_recruited: bool = false
@export var recruit_distance: float = 36.0
@export var speed: float = 85.0
@export var acceleration: float = 700.0
## Distância que mantém do jogador.
@export var follow_distance: float = 22.0
## Procura inimigos até esta distância (dele e do jogador).
@export var aggro_range: float = 120.0
@export var attack_range: float = 16.0
@export var attack_time: float = 0.25
@export var attack_cooldown: float = 0.7
@export var down_time: float = 4.0

@export_group("Caminho")
## Mais longe que isso do jogador: anda mais rápido para alcançar.
@export var catch_up_distance: float = 80.0
@export var catch_up_mult: float = 1.5
## Tempo andando sem sair do lugar até tentar desviar.
@export var stuck_time: float = 0.5
## Quanto tempo desliza pela parede ao desviar.
@export var unstick_time: float = 0.4
## Desvios seguidos até desistir do inimigo.
@export var max_unsticks: int = 3
## Tempo que ignora um inimigo sem caminho.
@export var give_up_time: float = 3.0
## Na troca de sala, entra junto se estiver até esta distância do jogador.
@export var room_follow_distance: float = 140.0

var state: State = State.WAIT
var player: Node2D
var enemy: Node2D
var facing: Vector2 = Vector2.DOWN

var _state_time: float = 0.0
var _attack_cd: float = 0.0
var _stuck: float = 0.0
var _last_pos: Vector2
var _check_t: float = 0.0
var _unstick_t: float = 0.0
var _unstick_dir: Vector2 = Vector2.ZERO
var _unsticks: int = 0
var _wall_normal: Vector2 = Vector2.ZERO
## Inimigos sem caminho: nó -> tempo que falta para tentar de novo.
var _ignored: Dictionary = {}

@onready var health: Health = $Health
@onready var status: StatusEffects = $StatusEffects
@onready var _agent: NavigationAgent2D = $NavigationAgent2D
@onready var _body: Node2D = $Body
@onready var _sword: Hitbox = $Sword
@onready var _hurtbox: Hurtbox = $Hurtbox
@onready var _hit_flash: HitFlash = $HitFlash
@onready var _state_label: Label = $StateLabel


func _ready() -> void:
	add_to_group("allies")
	_sword.stop()
	_hurtbox.hurt.connect(_on_hurt)
	health.died.connect(_knock_out)
	_last_pos = global_position
	_set_state(State.FOLLOW if starts_recruited else State.WAIT)


func _physics_process(delta: float) -> void:
	_state_time -= delta
	_attack_cd = maxf(0.0, _attack_cd - delta)
	for e: Variant in _ignored.keys():
		_ignored[e] -= delta
		if not is_instance_valid(e) or _ignored[e] <= 0.0:
			_ignored.erase(e)
	if not is_instance_valid(player):
		player = get_tree().get_first_node_in_group("player") as Node2D
		if not player:
			return
	if status.is_frozen():
		velocity = Vector2.ZERO
		move_and_slide()
		return
	match state:
		State.WAIT:
			velocity = Vector2.ZERO
			if global_position.distance_to(player.global_position) < recruit_distance:
				_set_state(State.FOLLOW)
				FloatText.spawn(get_parent(), global_position + Vector2(0, -24), "Vamos!", Color(0.6, 1, 0.7))
				recruited.emit()
		State.FOLLOW:
			enemy = _nearest_enemy()
			if enemy:
				_set_state(State.FIGHT)
			else:
				var d := global_position.distance_to(player.global_position)
				if d > follow_distance:
					_go_to(player.global_position, speed * (catch_up_mult if d > catch_up_distance else 1.0), delta)
				else:
					_brake(delta)
		State.FIGHT:
			if not _valid_enemy(enemy):
				enemy = _nearest_enemy()
				if not enemy:
					_set_state(State.FOLLOW)
					return
			var to := enemy.global_position - global_position
			if to.length() <= attack_range + 6.0:
				_brake(delta)
				if _attack_cd <= 0.0:
					_start_attack(to.normalized())
			elif _unsticks >= max_unsticks or not _can_reach(enemy.global_position):
				_give_up_enemy()
			else:
				_go_to(enemy.global_position, speed, delta)
		State.ATTACK:
			_brake(delta)
			if _state_time <= 0.0:
				_sword.stop()
				_attack_cd = attack_cooldown
				_set_state(State.FIGHT)
		State.DOWN:
			velocity = Vector2.ZERO
			_body.rotation = PI / 2.0
			if _state_time <= 0.0:
				_body.rotation = 0.0
				health.reset()
				_hurtbox.invincible = false
				_set_state(State.FOLLOW)
	move_and_slide()
	_wall_normal = get_slide_collision(0).get_normal() if get_slide_collision_count() > 0 else Vector2.ZERO
	if velocity.length() > 5.0:
		facing = velocity.normalized()
	if state != State.WAIT and state != State.DOWN:
		_check_stuck(delta)
	queue_redraw()


func _go_to(point: Vector2, spd: float, delta: float) -> void:
	spd *= status.speed_mult()
	# Desviando: desliza pela parede e depois volta ao caminho.
	if _unstick_t > 0.0:
		_unstick_t -= delta
		velocity = velocity.move_toward(_unstick_dir * spd, acceleration * 2.0 * delta)
		return
	if _agent.target_position.distance_to(point) > 4.0:
		_agent.target_position = point
	if _agent.is_navigation_finished():
		# Chegou ao ponto mais perto; se o alvo não tem caminho, espera aqui.
		if not _agent.is_target_reachable():
			_brake(delta)
			return
		velocity = velocity.move_toward(global_position.direction_to(point) * spd, acceleration * delta)
		return
	var dir := global_position.direction_to(_agent.get_next_path_position())
	velocity = velocity.move_toward(dir * spd, acceleration * delta)


## Há caminho até o ponto? (o fim do caminho fica perto dele)
func _can_reach(point: Vector2) -> bool:
	if _agent.target_position.distance_to(point) > 4.0:
		return true  # caminho novo ainda não calculado: tenta
	return _agent.get_final_position().distance_to(point) < attack_range + 12.0


func _give_up_enemy() -> void:
	_ignored[enemy] = give_up_time
	enemy = null
	_unsticks = 0
	_set_state(State.FOLLOW)


func _brake(delta: float) -> void:
	velocity = velocity.move_toward(Vector2.ZERO, acceleration * delta)


## Inimigo mais perto, vivo, que dá para ver (sem parede no meio).
func _nearest_enemy() -> Node2D:
	var best: Node2D = null
	var best_d := INF
	for n in get_tree().get_nodes_in_group("enemies"):
		if not _valid_enemy(n) or _ignored.has(n):
			continue
		var e := n as Node2D
		var d := global_position.distance_to(e.global_position)
		if d > aggro_range or player.global_position.distance_to(e.global_position) > aggro_range * 1.3:
			continue
		var q := PhysicsRayQueryParameters2D.create(global_position + Vector2(0, -6), e.global_position + Vector2(0, -6), 1)
		if not get_world_2d().direct_space_state.intersect_ray(q).is_empty():
			continue
		if d < best_d:
			best_d = d
			best = e
	return best


func _valid_enemy(e: Variant) -> bool:
	if not is_instance_valid(e) or (e as Node).is_queued_for_deletion():
		return false
	# Chefe dormindo não conta.
	return not (e is Boss and (e as Boss).state == Boss.State.SLEEP)


func _start_attack(dir: Vector2) -> void:
	facing = dir
	_sword.rotation = dir.angle()
	_sword.start()
	_set_state(State.ATTACK)
	_state_time = attack_time


## Travado (quer andar e não sai do lugar): desvia pela parede e refaz o caminho.
func _check_stuck(delta: float) -> void:
	_check_t += delta
	if _check_t < 0.25:
		return
	var wants := state == State.FOLLOW and global_position.distance_to(player.global_position) > follow_distance * 2.0 \
		and not (_agent.is_navigation_finished() and not _agent.is_target_reachable()) \
		or state == State.FIGHT
	var moved := global_position.distance_to(_last_pos)
	_stuck = _stuck + _check_t if wants and moved < 3.0 and _unstick_t <= 0.0 else 0.0
	if moved > 12.0:
		_unsticks = 0
	_last_pos = global_position
	_check_t = 0.0
	if _stuck >= stuck_time:
		_unstick()


func _unstick() -> void:
	_stuck = 0.0
	_unsticks += 1
	var to := global_position.direction_to(_agent.get_next_path_position())
	var n := _wall_normal if _wall_normal != Vector2.ZERO else -to
	# Anda ao longo da parede para o lado do caminho; alterna a cada tentativa.
	var side := n.orthogonal()
	if side.dot(to) < 0.0:
		side = -side
	if _unsticks % 2 == 0:
		side = -side
	_unstick_dir = (side + n * 0.4).normalized()
	_unstick_t = unstick_time
	# Força calcular o caminho de novo a partir daqui.
	_agent.target_position = global_position


func is_recruited() -> bool:
	return state != State.WAIT


## Troca de sala: se estava perto, entra junto, logo atrás do jogador.
## Longe, fica e vem andando depois.
func enter_room_with_player(from: Vector2) -> void:
	if global_position.distance_to(from) > room_follow_distance:
		return
	var behind := -(player.get("facing") as Vector2) if player.get("facing") != null else Vector2.DOWN
	for dir: Vector2 in [behind, behind.rotated(PI / 2), behind.rotated(-PI / 2), -behind]:
		var spot := player.global_position + dir * 16.0
		if not test_move(Transform2D(0.0, spot), Vector2.ZERO):
			global_position = spot
			velocity = Vector2.ZERO
			_last_pos = spot
			_unstick_t = 0.0
			_agent.target_position = spot
			if state == State.FIGHT or state == State.ATTACK:
				_sword.stop()
				_set_state(State.FOLLOW)
			return


func _on_hurt(hitbox: Hitbox) -> void:
	if state == State.DOWN or state == State.WAIT:
		return
	_hit_flash.flash()
	health.damage(hitbox.damage)
	if hitbox.effect:
		status.apply(hitbox.effect)
	velocity = hitbox.knockback_origin().direction_to(global_position) * hitbox.knockback
	_hurtbox.invincible = true
	get_tree().create_timer(0.6, false).timeout.connect(func() -> void:
		if state != State.DOWN:
			_hurtbox.invincible = false)


func apply_status(effect: StatusEffectData) -> void:
	if state != State.DOWN:
		status.apply(effect)


func _knock_out() -> void:
	_sword.stop()
	_hurtbox.invincible = true
	_set_state(State.DOWN)
	_state_time = down_time
	knocked_out.emit()


func _set_state(s: State) -> void:
	state = s
	_state_label.text = STATE_NAMES[s]


## Rastro do golpe.
func _draw() -> void:
	if state == State.ATTACK:
		var k := 1.0 - clampf(_state_time / attack_time, 0.0, 1.0)
		var a := facing.angle()
		draw_arc(Vector2(0, -6), 14.0, a - 1.2 + k * 0.6, a + 0.2 + k * 1.0, 10, Color(0.8, 1, 0.9, 1.0 - k), 2.0)
	if state == State.WAIT:
		var font := ThemeDB.fallback_font
		draw_string_outline(font, Vector2(-3, -26), "?", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, 3, Color.BLACK)
		draw_string(font, Vector2(-3, -26), "?", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color(0.6, 1, 0.7))
