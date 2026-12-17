class_name PowerItem
extends Node2D
## Item que sobe um pouco, cai devagar e é pego quando a nave encosta.
## Chama collect(data, arma) no `collector` (a nave).
## O item de arma alterna entre as armas da lista; vale a que estiver mostrando.

signal collected(item: PowerItem)

@export var data: PowerItemData
@export var collector: Node2D
## Área onde vive; some ao sair por baixo.
@export var bounds := Rect2(0, 0, 288, 360)
@export var fall_speed := 35.0
@export var pickup_radius := 14.0

var weapon: ShipWeapon
var _vel := Vector2(0, -70)
var _cycle_t := 0.0
var _cycle_i := 0
var _bob := 0.0


func _ready() -> void:
	_update_weapon()


func _update_weapon() -> void:
	if data and data.kind == PowerItemData.Kind.WEAPON and not data.weapons.is_empty():
		weapon = data.weapons[_cycle_i % data.weapons.size()]


func letter() -> String:
	return weapon.letter if weapon else data.letter


func color() -> Color:
	return weapon.color if weapon else data.color


func _physics_process(delta: float) -> void:
	_vel.y = move_toward(_vel.y, fall_speed, 90.0 * delta)
	position += _vel * delta
	position.x = clampf(position.x, bounds.position.x + 8, bounds.end.x - 8)
	_bob += delta
	if data.kind == PowerItemData.Kind.WEAPON:
		_cycle_t += delta
		if _cycle_t >= data.cycle_time:
			_cycle_t = 0.0
			_cycle_i += 1
			_update_weapon()
	if position.y > bounds.end.y + 20:
		queue_free()
		return
	if is_instance_valid(collector) and collector.call(&"can_collect") \
			and position.distance_to(collector.position) <= pickup_radius:
		collector.call(&"collect", data, weapon)
		collected.emit(self)
		queue_free()
	queue_redraw()


func _draw() -> void:
	var c := color()
	var s := 7.0 + sin(_bob * 6.0) * 0.6
	var r := Rect2(-s, -s, s * 2, s * 2)
	draw_rect(r.grow(1.5), Color(0.05, 0.02, 0.1))
	draw_rect(r, c)
	draw_rect(r.grow(-2), Color(1, 1, 1, 0.25), false, 1.0)
	# Letra sempre em pé (desfaz a rotação do Playfield).
	draw_set_transform(Vector2.ZERO, -global_rotation)
	draw_string(ThemeDB.fallback_font, Vector2(-8, 4), letter(), HORIZONTAL_ALIGNMENT_CENTER, 16, 11, Color.WHITE)
	draw_set_transform(Vector2.ZERO)
