class_name ShipGun
extends Node2D
## Arma da nave do jogador (e dos ajudantes). Atira "para cima" no jogo.
## Quem usa liga `firing` enquanto o botão estiver apertado.
## Tiros comuns e mísseis vão para o ShotPool; o laser é um raio desenhado aqui.

signal fired(weapon: ShipWeapon)
## Laser encostou num alvo (para faíscas).
signal laser_hit(target: Node2D, point: Vector2)

@export var weapon: ShipWeapon
@export var pool: ShotPool
## Nível do tiro (1 a 3).
@export_range(1, 3) var level := 1
## Grupo dos alvos do laser (mesmos alvos do pool dos tiros do jogador).
@export var target_group: StringName = &"shmup_enemy"

var firing := false
var focused := false
## Comprimento atual do laser (0 = desligado).
var laser_length := 0.0

var _cooldown := 0.0
var _pulse := 0.0


func _physics_process(delta: float) -> void:
	_cooldown -= delta
	_pulse += delta
	var shooting := firing and weapon != null and pool != null
	if not shooting or weapon.kind != ShipWeapon.Kind.LASER:
		if laser_length > 0.0:
			laser_length = 0.0
			queue_redraw()
	if not shooting:
		return
	if weapon.kind == ShipWeapon.Kind.LASER:
		_update_laser()
	if _cooldown <= 0.0:
		_cooldown = weapon.interval
		if weapon.kind == ShipWeapon.Kind.LASER:
			_laser_damage()
		else:
			_fire_bullets()
		fired.emit(weapon)


func _fire_bullets() -> void:
	var w := weapon
	var n: int = ShipWeapon.pick(w.shots_per_level, level, 1)
	var spread: float = deg_to_rad(ShipWeapon.pick(w.spread_per_level, level, 0.0))
	var spacing: float = ShipWeapon.pick(w.spacing_per_level, level, 0.0)
	if focused:
		spread *= w.focus_spread_scale
		spacing *= 0.6
	var origin := pool.to_local(global_position)
	for i in n:
		var t := 0.5 if n == 1 else float(i) / (n - 1)
		var a := -PI / 2.0 - spread / 2.0 + spread * t
		var pos := origin + Vector2((t - 0.5) * spacing * (n - 1), 0)
		var b := pool.fire(pos, a, w.speed, w.color, w.radius, w.shape, w.damage)
		b.life = 3.0
		if w.accel != 0.0:
			b.accel = w.accel
			b.max_speed = w.speed * 6.0
		b.homing = deg_to_rad(w.homing_deg)


func _laser_width() -> float:
	return ShipWeapon.pick(weapon.laser_width_per_level, level, 4.0)


## Acha o primeiro alvo na frente e corta o raio nele.
func _first_in_beam() -> Node2D:
	var origin := pool.to_local(global_position)
	var half := _laser_width() / 2.0
	var best: Node2D = null
	var best_y := -INF
	for n in get_tree().get_nodes_in_group(target_group):
		var t := n as Node2D
		if t == null or not t.call(&"can_be_hit"):
			continue
		var p := pool.to_local(t.global_position)
		var r := float(t.get(&"hit_radius"))
		if absf(p.x - origin.x) <= half + r and p.y < origin.y and p.y > best_y:
			best_y = p.y
			best = t
	return best


func _update_laser() -> void:
	var origin := pool.to_local(global_position)
	var t := _first_in_beam()
	var end_y := pool.bounds.position.y - 10.0
	if t:
		end_y = pool.to_local(t.global_position).y
	laser_length = maxf(origin.y - end_y, 0.0)
	queue_redraw()


func _laser_damage() -> void:
	var t := _first_in_beam()
	if t:
		var dmg: int = ShipWeapon.pick(weapon.laser_damage_per_level, level, 1)
		var point := t.global_position
		t.call(&"take_hit", dmg, pool.to_local(point))
		laser_hit.emit(t, pool.to_local(point))


func _draw() -> void:
	if laser_length <= 0.0:
		return
	var w := _laser_width() * (0.85 + 0.15 * sin(_pulse * 40.0))
	var c := weapon.color
	# Brilho largo, raio e miolo branco.
	draw_rect(Rect2(-w, -laser_length, w * 2.0, laser_length), Color(c, 0.18))
	draw_rect(Rect2(-w / 2.0, -laser_length, w, laser_length), Color(c, 0.75))
	draw_rect(Rect2(-w / 6.0, -laser_length, w / 3.0, laser_length), Color(1, 1, 1, 0.9))
	draw_circle(Vector2.ZERO, w * 0.8, Color(c, 0.8))
	draw_circle(Vector2(0, -laser_length), w, Color(1, 1, 1, 0.6))
