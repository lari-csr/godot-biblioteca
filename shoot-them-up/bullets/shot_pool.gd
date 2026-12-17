class_name ShotPool
extends Node2D
## Tiros reaproveitados: cada tiro é um objeto leve numa lista, sem nó.
## Nada é criado nem apagado durante o jogo: o tiro que some volta para a
## lista de livres. Colisão por distância (círculos) e um _draw só para todos.
##
## Alvos: nós do grupo `target_group` com
##   hit_radius: float, can_be_hit() -> bool, take_hit(dano, ponto)
## e, para raspão (opcional): graze_radius: float, graze(ponto).
## As posições ficam no espaço deste nó (o Playfield, se for filho dele).

signal bullet_hit(target: Node2D, point: Vector2, color: Color)
signal grazed(target: Node2D, point: Vector2)
## Tiros apagados por clear(true) (bomba): bom para virar pontos ou brilho.
signal cleared(points: PackedVector2Array)

enum Shape { ROUND, RICE, BOLT, MISSILE }

## Máximo de tiros ao mesmo tempo. Se acabar, o mais velho é reaproveitado.
@export var capacity := 2000
@export var target_group: StringName = &"shmup_player"
## Área onde os tiros vivem; fora dela (com a margem) eles somem.
@export var bounds := Rect2(0, 0, 288, 360)
@export var margin := 24.0
## Desenha os círculos de colisão (debug).
@export var show_hitboxes := false
## Liga o raspão (precisa de graze_radius e graze() no alvo).
@export var graze_enabled := true


class Shot:
	var pos: Vector2
	var center: Vector2  # posição sem a onda
	var angle: float
	var speed: float
	var accel: float
	var min_speed: float
	var max_speed: float
	var turn: float  # rad/s (curva)
	var homing: float  # rad/s (míssil)
	var wave_amp: float
	var wave_freq: float
	var age: float
	var life: float
	var radius: float
	var color: Color
	var shape: int
	var damage: int
	var grazed: bool


var _free: Array[Shot] = []
var _active: Array[Shot] = []
var _clears := 0  # muda a cada clear(), para o laço saber se a lista foi limpa
# Alvos do frame (posição local, raio, raio do raspão, nó).
var _t_pos: PackedVector2Array = []
var _t_rad: PackedFloat32Array = []
var _t_graze: PackedFloat32Array = []
var _t_node: Array[Node2D] = []


func _ready() -> void:
	for i in capacity:
		_free.append(Shot.new())


## Dispara um tiro. angle em radianos (0 = direita, PI/2 = para baixo).
func fire(pos: Vector2, angle: float, speed: float, color: Color, radius := 3.0,
		shape: Shape = Shape.ROUND, damage := 1) -> Shot:
	var b: Shot
	if _free.is_empty():
		b = _active.pop_front()
	else:
		b = _free.pop_back()
	b.pos = pos
	b.center = pos
	b.angle = angle
	b.speed = speed
	b.accel = 0.0
	b.min_speed = 0.0
	b.max_speed = 2000.0
	b.turn = 0.0
	b.homing = 0.0
	b.wave_amp = 0.0
	b.wave_freq = 0.0
	b.age = 0.0
	b.life = 12.0
	b.radius = radius
	b.color = color
	b.shape = shape
	b.damage = damage
	b.grazed = false
	_active.append(b)
	return b  # quem chamou ajusta aceleração, curva, onda...


func active_count() -> int:
	return _active.size()


## Apaga todos os tiros. as_points: emite `cleared` com as posições (bomba).
func clear(as_points := false) -> void:
	if as_points and not _active.is_empty():
		var pts := PackedVector2Array()
		for b in _active:
			pts.append(b.pos)
		cleared.emit(pts)
	for b in _active:
		_free.append(b)
	_active.clear()
	_clears += 1
	queue_redraw()


## Posições dos tiros (para debug e testes).
func positions() -> PackedVector2Array:
	var pts := PackedVector2Array()
	for b in _active:
		pts.append(b.pos)
	return pts


func _physics_process(delta: float) -> void:
	_collect_targets()
	var area := bounds.grow(margin)
	var clears := _clears
	var i := _active.size() - 1
	while i >= 0:
		var b := _active[i]
		var keep := _move(b, delta) and area.has_point(b.pos)
		if keep:
			keep = not _collide(b)
			if _clears != clears:
				break  # quem levou o tiro limpou a tela (morte, bomba)
		if not keep:
			_active[i] = _active[_active.size() - 1]
			_active.pop_back()
			_free.append(b)
		i -= 1
	queue_redraw()


func _collect_targets() -> void:
	_t_pos.clear()
	_t_rad.clear()
	_t_graze.clear()
	_t_node.clear()
	for n in get_tree().get_nodes_in_group(target_group):
		var t := n as Node2D
		if t == null or not t.call(&"can_be_hit"):
			continue
		_t_pos.append(to_local(t.global_position))
		_t_rad.append(float(t.get(&"hit_radius")))
		var g: float = float(t.get(&"graze_radius")) if graze_enabled and &"graze_radius" in t else 0.0
		_t_graze.append(g)
		_t_node.append(t)


## Anda um passo; devolve false quando o tempo de vida acaba.
func _move(b: Shot, delta: float) -> bool:
	b.age += delta
	if b.age > b.life:
		return false
	if b.accel != 0.0:
		b.speed = clampf(b.speed + b.accel * delta, b.min_speed, b.max_speed)
	if b.turn != 0.0:
		b.angle += b.turn * delta
	if b.homing > 0.0:
		var t := _nearest(b.center)
		if t >= 0:
			var want := (_t_pos[t] - b.center).angle()
			b.angle = rotate_toward(b.angle, want, b.homing * delta)
	var dir := Vector2.from_angle(b.angle)
	b.center += dir * b.speed * delta
	if b.wave_amp != 0.0:
		b.pos = b.center + dir.orthogonal() * sin(b.age * b.wave_freq * TAU) * b.wave_amp
	else:
		b.pos = b.center
	return true


## Confere os alvos; devolve true se o tiro acertou (e some).
func _collide(b: Shot) -> bool:
	for t in _t_pos.size():
		var d2 := b.pos.distance_squared_to(_t_pos[t])
		var r := b.radius + _t_rad[t]
		if d2 <= r * r:
			var node := _t_node[t]
			bullet_hit.emit(node, b.pos, b.color)
			node.call(&"take_hit", b.damage, b.pos)
			return true
		var g := _t_graze[t]
		if not b.grazed and g > 0.0 and d2 <= (g + b.radius) * (g + b.radius):
			b.grazed = true  # cada tiro dá raspão uma vez só
			var node := _t_node[t]
			node.call(&"graze", b.pos)
			grazed.emit(node, b.pos)
	return false


func _nearest(from: Vector2) -> int:
	var best := -1
	var best_d := INF
	for t in _t_pos.size():
		var d := from.distance_squared_to(_t_pos[t])
		if d < best_d:
			best_d = d
			best = t
	return best


func _draw() -> void:
	var outline := Color(0.05, 0.02, 0.1, 0.9)
	for b in _active:
		var dir := Vector2.from_angle(b.angle)
		match b.shape:
			Shape.ROUND:
				# Borda escura + cor + miolo branco: aparece em qualquer fundo.
				draw_circle(b.pos, b.radius + 1.2, outline)
				draw_circle(b.pos, b.radius, b.color)
				draw_circle(b.pos, b.radius * 0.5, Color.WHITE)
			Shape.RICE:
				var d := dir * b.radius * 1.4
				draw_line(b.pos - d, b.pos + d, outline, b.radius * 2.0 + 2.0)
				draw_line(b.pos - d, b.pos + d, b.color, b.radius * 2.0)
				draw_line(b.pos - d * 0.6, b.pos + d * 0.6, Color.WHITE, b.radius * 0.8)
			Shape.BOLT:
				# Tiro do jogador: fino e meio transparente, para não esconder os inimigos.
				draw_line(b.pos - dir * 8.0, b.pos + dir * 3.0, Color(b.color, 0.55), b.radius * 2.0)
			Shape.MISSILE:
				draw_line(b.pos - dir * 6.0, b.pos, Color(1, 0.6, 0.2, 0.6), 2.0)
				draw_circle(b.pos, b.radius, b.color)
	if show_hitboxes:
		for b in _active:
			draw_arc(b.pos, b.radius, 0, TAU, 10, Color(0, 1, 0, 0.9), 1.0)
