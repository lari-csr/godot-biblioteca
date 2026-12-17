class_name BossShip
extends Node2D
## Chefe: entra, balança e atira os padrões da fase atual.
## A vida é dividida em fases (BossData.phases); cada uma tem tempo limite.
## Partes (BossPart, filhos) podem ser destruídas separadamente.
## Pisca ao levar tiro. Alvo dos tiros do jogador: grupo "shmup_enemy".

signal phase_started(index: int, phase: BossPhase)
## timed_out: acabou o tempo. bonus: pontos ganhos (0 se acabou o tempo).
signal phase_ended(index: int, timed_out: bool, bonus: int)
signal damaged(point: Vector2)
signal part_destroyed(part: BossPart)
## Vida zerada (começa a explodir).
signal defeated(boss: BossShip)
## Explosões em série enquanto morre.
signal dying_blast(point: Vector2, size: float)
## Acabou de explodir (pode mostrar o resultado).
signal finished

enum State { ENTER, FIGHT, PAUSE, DYING }

@export var data: BossData
@export var target: Node2D
@export var pool: ShotPool
@export var body_emitter: PatternEmitter
@export var flash: FlashOnHit
## Área do jogo (o centro do balanço é o meio dela).
@export var bounds := Rect2(0, 0, 288, 360)
## Segundos explodindo antes de `finished`.
@export var dying_time := 2.0

var state: State = State.ENTER
var phase_index := 0
var phase_hp := 0
var time_left := 0.0
var hit_radius := 22.0
var parts: Array[BossPart] = []

var _t := 0.0
var _pause_left := 0.0
var _dying_left := 0.0
var _blast_cd := 0.0


func _ready() -> void:
	hit_radius = data.hit_radius
	position = Vector2(bounds.get_center().x, -60.0)
	for c in find_children("*", "BossPart", true, false):
		var p := c as BossPart
		parts.append(p)
		p.emitter.pool = pool
		p.emitter.target = target
		p.destroyed.connect(func(part: BossPart) -> void: part_destroyed.emit(part))
	body_emitter.pool = pool
	body_emitter.target = target
	_set_firing(false)


func phase() -> BossPhase:
	return data.phases[phase_index]


## Vida total que falta (0 a 1) e a fração de cada fase, para a barra dividida.
func phase_ratio() -> float:
	return float(phase_hp) / maxf(phase().hp, 1)


func _physics_process(delta: float) -> void:
	_t += delta
	match state:
		State.ENTER:
			position.y = move_toward(position.y, data.hover_y, data.enter_speed * delta)
			if position.y >= data.hover_y:
				_start_phase(0)
		State.FIGHT:
			_sway(delta)
			time_left -= delta
			if time_left <= 0.0:
				_end_phase(true)
		State.PAUSE:
			_sway(delta)
			_pause_left -= delta
			if _pause_left <= 0.0:
				_start_phase(phase_index + 1)
		State.DYING:
			position += Vector2(randf_range(-1, 1), randf_range(-1, 1)) * 1.5
			_dying_left -= delta
			_blast_cd -= delta
			if _blast_cd <= 0.0:
				_blast_cd = 0.12
				dying_blast.emit(position + Vector2(randf_range(-30, 30), randf_range(-20, 20)), randf_range(8, 18))
			if _dying_left <= 0.0:
				dying_blast.emit(position, 40.0)
				finished.emit()
				queue_free()
	_check_contact()


func _sway(delta: float) -> void:
	var p := phase()
	var want_x := bounds.get_center().x + sin(_t * p.sway_speed) * p.sway_amplitude
	position.x = move_toward(position.x, want_x, 120.0 * delta)
	position.y = move_toward(position.y, data.hover_y, 40.0 * delta)


func _start_phase(i: int) -> void:
	phase_index = i
	var p := phase()
	phase_hp = p.hp
	time_left = p.time_limit
	state = State.FIGHT
	body_emitter.patterns = p.patterns
	for part in parts:
		part.emitter.rate_scale = p.parts_rate
		part.emitter.restart()
	_set_firing(true)
	phase_started.emit(i, p)


func _end_phase(timed_out: bool) -> void:
	_set_firing(false)
	var p := phase()
	var bonus := 0 if timed_out else p.bonus + int(time_left) * p.time_bonus
	phase_ended.emit(phase_index, timed_out, bonus)
	if phase_index >= data.phases.size() - 1:
		state = State.DYING
		phase_hp = 0
		_dying_left = dying_time
		defeated.emit(self)
	else:
		state = State.PAUSE
		_pause_left = data.phase_pause


func _set_firing(on: bool) -> void:
	body_emitter.active = on
	for part in parts:
		part.active = on


func _check_contact() -> void:
	if state == State.DYING or not is_instance_valid(target) or not target.call(&"can_be_hit"):
		return
	var tp := (get_parent() as Node2D).to_local(target.global_position)
	if position.distance_to(tp) <= hit_radius + float(target.get(&"hit_radius")):
		target.call(&"take_hit", 1, tp)


func can_be_hit() -> bool:
	return state == State.FIGHT


func take_hit(damage: int, point: Vector2) -> void:
	if not can_be_hit():
		return
	phase_hp -= damage
	flash.flash()
	damaged.emit(point)
	if phase_hp <= 0:
		_end_phase(false)


## Debug/teste: termina a fase atual como se tivesse zerado a vida.
func force_end_phase() -> void:
	if state == State.FIGHT:
		phase_hp = 0
		_end_phase(false)
