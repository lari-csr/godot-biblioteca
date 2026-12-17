class_name Projectile
extends Node2D
## Projétil que persegue o alvo. Se o alvo morrer, vai até o último lugar dele.
## Ao chegar: dano (em área se splash_radius > 0), lentidão e queimadura.

## Para o efeito de explosão.
signal impact(at: Vector2, radius: float, color: Color)

var tower: Tower   # para somar dano e abates (pode ser vendida no meio)
var target: Enemy
var damage := 10.0
var damage_type := EnemyData.DamageType.PHYSICAL
var speed := 600.0
var splash_radius := 0.0
var hits_air := true
var slow_amount := 0.0
var slow_time := 0.0
var burn_dps := 0.0
var burn_time := 0.0
var color := Color.WHITE
var radius := 4.0
var enemy_group: StringName = &"enemies"

var _goal := Vector2.ZERO
var _trail: Array[Vector2] = []


func _ready() -> void:
	z_index = 8
	if target:
		_goal = target.global_position


func _process(delta: float) -> void:
	if is_instance_valid(target) and target.is_alive():
		_goal = target.global_position + (Vector2(0, -10) if target.data.flying else Vector2.ZERO)
	_trail.push_front(global_position)
	if _trail.size() > 5:
		_trail.pop_back()
	var to := _goal - global_position
	var step := speed * delta
	if to.length() <= step:
		global_position = _goal
		_hit()
		return
	global_position += to.normalized() * step
	rotation = to.angle()
	queue_redraw()


func _hit() -> void:
	if splash_radius > 0.0:
		for n in get_tree().get_nodes_in_group(enemy_group):
			var e := n as Enemy
			if e and e.is_targetable() and (hits_air or not e.data.flying) \
					and e.global_position.distance_to(_goal) <= splash_radius + e.data.size:
				_apply(e)
		impact.emit(_goal, splash_radius, color)
	else:
		if is_instance_valid(target) and target.is_alive():
			_apply(target)
		impact.emit(_goal, 0.0, color)
	queue_free()


func _apply(e: Enemy) -> void:
	var real := e.take_damage(damage, damage_type)
	if e.is_alive():
		if slow_amount > 0.0:
			e.apply_slow(slow_amount, slow_time)
		if burn_dps > 0.0:
			e.apply_burn(burn_dps, burn_time)
	if is_instance_valid(tower):
		tower.add_result(real, not e.is_alive())


func _draw() -> void:
	# rastro (em coordenadas locais)
	for i in _trail.size():
		var p := to_local(_trail[i])
		draw_circle(p, radius * (1.0 - i * 0.18), Color(color.r, color.g, color.b, 0.35 - i * 0.06))
	draw_circle(Vector2.ZERO, radius, color)
	draw_circle(Vector2.ZERO, radius * 0.5, Color(1, 1, 1, 0.9))
