class_name Gun
extends Node2D
## Arma: dispara os WeaponData pelo BulletPool, com intervalo, munição e recarga.
## Fica na ponta do cano (a posição deste nó é de onde o tiro sai).

signal fired(weapon: WeaponData, direction: Vector2)
signal weapon_changed(weapon: WeaponData, index: int)
signal ammo_changed(ammo: int, magazine: int)
signal reload_started(time: float)
signal reload_finished

@export var weapons: Array[WeaponData] = []
@export var pool: BulletPool
## Camadas que os tiros acertam (paredes + alvos).
@export_flags_2d_physics var hit_mask: int = 1
## Desligado: munição infinita, sem recarga.
@export var ammo_enabled: bool = true
## Multiplicador de dano (melhorias).
@export var damage_mult: float = 1.0
## Tiro triplo: dois tiros a mais, abertos para os lados.
@export var triple_shot: bool = false
@export var triple_angle_degrees: float = 14.0

var index: int = 0
var _cooldown: float = 0.0
var _reload_left: float = 0.0
var _ammo: Array[int] = []


func _ready() -> void:
	set_weapons(weapons)


## Troca a lista de armas (e enche os pentes).
func set_weapons(list: Array[WeaponData]) -> void:
	weapons = list
	index = 0
	_reload_left = 0.0
	_ammo.clear()
	for w in weapons:
		_ammo.append(w.magazine)


func current() -> WeaponData:
	return weapons[index] if index < weapons.size() else null


func ammo() -> int:
	return _ammo[index] if index < _ammo.size() else 0


func is_reloading() -> bool:
	return _reload_left > 0.0


## 0 a 1 enquanto recarrega.
func reload_progress() -> float:
	var w := current()
	if not w or not is_reloading():
		return 0.0
	return 1.0 - _reload_left / w.reload_time


func _physics_process(delta: float) -> void:
	_cooldown = maxf(_cooldown - delta, -0.05)
	if _reload_left > 0.0:
		_reload_left -= delta
		if _reload_left <= 0.0:
			_ammo[index] = current().magazine
			ammo_changed.emit(ammo(), current().magazine)
			reload_finished.emit()


## Tenta atirar na direção dada. Devolve true se saiu tiro.
func try_fire(direction: Vector2) -> bool:
	var w := current()
	if not w or not pool or _cooldown > 0.0 or is_reloading():
		return false
	if ammo_enabled and _ammo[index] <= 0:
		reload()
		return false
	# Soma o intervalo (em vez de zerar) para manter o ritmo de armas rápidas.
	_cooldown += w.fire_interval
	var dirs: Array[Vector2] = []
	var n := maxi(1, w.bullets_per_shot)
	for i in n:
		var a := 0.0 if n == 1 else lerpf(-w.spread_degrees / 2.0, w.spread_degrees / 2.0, float(i) / (n - 1))
		a += randf_range(-w.random_spread_degrees, w.random_spread_degrees) / 2.0
		dirs.append(direction.rotated(deg_to_rad(a)))
	if triple_shot:
		for side in [-1.0, 1.0]:
			dirs.append(direction.rotated(deg_to_rad(triple_angle_degrees * side)))
	var dmg := maxi(1, roundi(w.damage * damage_mult))
	for d in dirs:
		var speed := w.bullet_speed * randf_range(0.95, 1.05) if n > 1 else w.bullet_speed
		pool.fire(global_position, d * speed, dmg, hit_mask, w.color, w.bullet_radius,
			w.pierce, w.max_range / speed, w.knockback)
	if ammo_enabled:
		_ammo[index] -= 1
		ammo_changed.emit(_ammo[index], w.magazine)
	fired.emit(w, direction)
	if ammo_enabled and _ammo[index] <= 0:
		reload()
	return true


func reload() -> void:
	var w := current()
	if not w or not ammo_enabled or is_reloading() or _ammo[index] >= w.magazine:
		return
	_reload_left = w.reload_time
	reload_started.emit(w.reload_time)


func select(i: int) -> void:
	if i < 0 or i >= weapons.size() or i == index:
		return
	_reload_left = 0.0  # trocar cancela a recarga
	index = i
	_cooldown = maxf(_cooldown, 0.1)
	weapon_changed.emit(current(), index)
	ammo_changed.emit(ammo(), current().magazine)


func next(step: int) -> void:
	if weapons.size() > 1:
		select(posmod(index + step, weapons.size()))


## Enche todos os pentes (troca de onda pelo debug).
func refill() -> void:
	_reload_left = 0.0
	for i in weapons.size():
		_ammo[i] = weapons[i].magazine
	if current():
		ammo_changed.emit(ammo(), current().magazine)
