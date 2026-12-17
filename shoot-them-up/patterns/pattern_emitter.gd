class_name PatternEmitter
extends Node2D
## Roda uma lista de BulletPattern ao mesmo tempo (padrões combinados).
## Coloque como filho de quem atira (inimigo, chefe, parte do chefe).

## Avisa a cada rajada (para som).
signal fired(pattern: BulletPattern)

@export var patterns: Array[BulletPattern] = []:
	set(v):
		patterns = v
		_reset()
@export var pool: ShotPool
## Em quem mirar (o jogador).
@export var target: Node2D
@export var active := true
## 1 = normal; maior = atira mais rápido.
@export var rate_scale := 1.0

# Estado de cada padrão: [tempo até a próxima, giro acumulado, disparos restantes da rajada].
var _state: Array = []


func _ready() -> void:
	_reset()


func _reset() -> void:
	_state.clear()
	for p in patterns:
		_state.append([p.start_delay if p else 0.0, 0.0, 0])


func _physics_process(delta: float) -> void:
	if not active or pool == null:
		return
	for i in patterns.size():
		var p := patterns[i]
		if p == null:
			continue
		var s: Array = _state[i]
		s[0] -= delta * rate_scale
		while s[0] <= 0.0:
			if s[2] <= 0:
				s[2] = p.burst  # começa rajada nova
			var shot_index: int = p.burst - s[2]
			fire_pattern(p, s[1], shot_index)
			s[2] -= 1
			if s[2] > 0:
				s[0] += p.burst_gap
			else:
				s[0] += p.interval
				s[1] += deg_to_rad(p.spin_deg)


## Dispara uma rajada de um padrão agora. spin: giro extra (rad).
func fire_pattern(p: BulletPattern, spin := 0.0, shot_index := 0) -> void:
	var origin := pool.to_local(global_position)
	var base := deg_to_rad(p.angle_deg)
	if p.aims() and is_instance_valid(target):
		base = (pool.to_local(target.global_position) - origin).angle()
	base += spin
	var angs := p.angles(base)
	var speed := p.speed + p.speed_step * shot_index
	for i in angs.size():
		var a := angs[i]
		var pos := origin + Vector2.from_angle(a).orthogonal() * p.side_offset(i)
		var b := pool.fire(pos, a, speed, p.color, p.radius, p.shape)
		b.accel = p.accel
		b.min_speed = p.min_speed
		b.max_speed = p.max_speed
		b.turn = deg_to_rad(p.turn_deg)
		if p.kind == BulletPattern.Kind.WAVE or p.wave_amp != 0.0:
			b.wave_amp = p.wave_amp
			b.wave_freq = p.wave_freq
	fired.emit(p)


## Recomeça os tempos (ao trocar de fase do chefe, por exemplo).
func restart() -> void:
	_reset()
