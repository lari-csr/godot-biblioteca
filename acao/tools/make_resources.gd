extends SceneTree
# Cria os .tres de armas, inimigos, itens, melhorias e ondas.
# godot --headless --path . -s res://tools/make_resources.gd
# Depois de criados, edite os .tres no editor (este script sobrescreve).

func save(res: Resource, path: String) -> void:
	print(path, ": ", error_string(ResourceSaver.save(res, path)))


# Som de cada arma (id do autoload Sfx, tom).
const WEAPON_SOUNDS := {
	"pistol": [&"shoot", 1.0], "shotgun": [&"shot_heavy", 1.0], "machine_gun": [&"shoot", 1.3],
	"piercer": [&"shot_pierce", 1.0], "enemy_shot": [&"enemy_shot", 1.0],
}


func weapon(path: String, props: Dictionary) -> void:
	var w := WeaponData.new()
	for k: String in props:
		w.set(k, props[k])
	var snd: Array = WEAPON_SOUNDS.get(path.get_file().get_basename(), [&"shoot", 1.0])
	w.sound = snd[0]
	w.sound_pitch = snd[1]
	save(w, path)


func enemy(path: String, props: Dictionary) -> void:
	var e := EnemyData.new()
	for k: String in props:
		e.set(k, props[k])
	save(e, path)


func pickup(path: String, props: Dictionary) -> void:
	var p := PickupData.new()
	for k: String in props:
		p.set(k, props[k])
	save(p, path)


func upgrade(path: String, props: Dictionary) -> void:
	var u := UpgradeData.new()
	for k: String in props:
		u.set(k, props[k])
	save(u, path)


func group(e: EnemyData, count: int, interval: float, delay: float = 0.0) -> WaveGroup:
	var g := WaveGroup.new()
	g.enemy = e
	g.count = count
	g.interval = interval
	g.start_delay = delay
	return g


func wave(groups: Array[WaveGroup]) -> WaveData:
	var w := WaveData.new()
	w.groups = groups
	return w


func _init() -> void:
	# Armas
	weapon("res://weapons/pistol.tres", {"display_name": "Pistola", "damage": 12, "fire_interval": 0.28,
		"bullet_speed": 460.0, "random_spread_degrees": 3.0, "max_range": 420.0, "knockback": 90.0,
		"magazine": 12, "reload_time": 0.9, "color": Color(1, 0.9, 0.45), "shake": 0.8})
	weapon("res://weapons/shotgun.tres", {"display_name": "Espingarda", "damage": 8, "fire_interval": 0.7,
		"bullet_speed": 420.0, "bullets_per_shot": 7, "spread_degrees": 34.0, "random_spread_degrees": 6.0,
		"max_range": 230.0, "knockback": 70.0, "magazine": 6, "reload_time": 1.4,
		"color": Color(1, 0.6, 0.3), "bullet_radius": 2.0, "shake": 2.5, "recoil": 90.0})
	weapon("res://weapons/machine_gun.tres", {"display_name": "Metralhadora", "damage": 6, "fire_interval": 0.07,
		"bullet_speed": 520.0, "random_spread_degrees": 9.0, "max_range": 380.0, "knockback": 35.0,
		"magazine": 40, "reload_time": 1.6, "color": Color(0.6, 1, 0.6), "bullet_radius": 2.0, "shake": 0.5, "recoil": 6.0})
	weapon("res://weapons/piercer.tres", {"display_name": "Perfurante", "damage": 26, "fire_interval": 0.6,
		"bullet_speed": 760.0, "random_spread_degrees": 0.0, "pierce": 6, "max_range": 600.0, "knockback": 60.0,
		"magazine": 5, "reload_time": 1.5, "color": Color(0.45, 0.9, 1), "bullet_radius": 3.0, "shake": 1.8, "recoil": 40.0})
	weapon("res://weapons/enemy_shot.tres", {"display_name": "Tiro inimigo", "damage": 1, "fire_interval": 1.3,
		"bullet_speed": 150.0, "random_spread_degrees": 4.0, "max_range": 400.0, "knockback": 160.0,
		"color": Color(1, 0.35, 0.7), "bullet_radius": 3.5, "shake": 0.0})

	# Inimigos
	enemy("res://enemies/runner.tres", {"display_name": "Corredor", "behavior": EnemyData.Behavior.CHASE,
		"max_health": 24, "speed": 85.0, "radius": 7.0, "sides": 3, "color": Color(0.92, 0.32, 0.36),
		"coins_min": 1, "coins_max": 2, "powerup_chance": 0.04})
	enemy("res://enemies/shooter.tres", {"display_name": "Atirador", "behavior": EnemyData.Behavior.KEEP_DISTANCE,
		"max_health": 30, "speed": 60.0, "radius": 7.5, "sides": 4, "color": Color(0.65, 0.4, 0.95),
		"preferred_distance": 150.0, "weapon": load("res://weapons/enemy_shot.tres"),
		"coins_min": 2, "coins_max": 3, "powerup_chance": 0.08})
	enemy("res://enemies/tank.tres", {"display_name": "Tanque", "behavior": EnemyData.Behavior.CHASE,
		"max_health": 260, "speed": 32.0, "acceleration": 200.0, "contact_damage": 2, "knockback_resistance": 0.85,
		"radius": 14.0, "sides": 6, "color": Color(0.45, 0.62, 0.45),
		"coins_min": 6, "coins_max": 9, "powerup_chance": 0.5})
	enemy("res://enemies/kamikaze.tres", {"display_name": "Kamikaze", "behavior": EnemyData.Behavior.KAMIKAZE,
		"max_health": 14, "speed": 120.0, "acceleration": 900.0, "contact_damage": 0, "radius": 6.0, "sides": 0,
		"color": Color(1, 0.6, 0.2), "coins_min": 1, "coins_max": 2, "powerup_chance": 0.05})

	# Itens
	pickup("res://pickups/coin.tres", {"kind": PickupData.Kind.COIN, "display_name": "Moeda", "amount": 1,
		"color": Color(1, 0.85, 0.3), "magnet": true, "lifetime": 15.0})
	pickup("res://pickups/heal.tres", {"kind": PickupData.Kind.HEAL, "display_name": "Cura", "amount": 1,
		"color": Color(0.4, 1, 0.5), "magnet": false, "lifetime": 10.0})
	pickup("res://pickups/speed.tres", {"kind": PickupData.Kind.SPEED, "display_name": "Velocidade", "duration": 8.0,
		"color": Color(0.4, 0.8, 1), "magnet": false, "lifetime": 10.0})
	pickup("res://pickups/triple.tres", {"kind": PickupData.Kind.TRIPLE, "display_name": "Tiro triplo", "duration": 8.0,
		"color": Color(1, 0.5, 0.9), "magnet": false, "lifetime": 10.0})

	# Melhorias
	upgrade("res://upgrades/damage.tres", {"kind": UpgradeData.Kind.DAMAGE, "title": "Dano",
		"description": "+20% de dano em todas as armas", "amount": 0.2, "color": Color(1, 0.5, 0.4)})
	upgrade("res://upgrades/speed.tres", {"kind": UpgradeData.Kind.SPEED, "title": "Velocidade",
		"description": "+12% de velocidade de movimento", "amount": 0.12, "color": Color(0.4, 0.8, 1)})
	upgrade("res://upgrades/health.tres", {"kind": UpgradeData.Kind.MAX_HEALTH, "title": "Vida",
		"description": "+1 coração e cura 1", "amount": 1.0, "color": Color(0.4, 1, 0.5)})

	# Ondas
	var runner := load("res://enemies/runner.tres") as EnemyData
	var shooter := load("res://enemies/shooter.tres") as EnemyData
	var tank := load("res://enemies/tank.tres") as EnemyData
	var kamikaze := load("res://enemies/kamikaze.tres") as EnemyData
	var ws := WaveSet.new()
	ws.waves = [
		wave([group(runner, 6, 0.9)]),
		wave([group(runner, 10, 0.7), group(shooter, 2, 3.0, 2.0)]),
		wave([group(runner, 8, 0.8), group(kamikaze, 5, 1.5, 1.0), group(shooter, 2, 3.0, 3.0)]),
		wave([group(tank, 1, 1.0), group(runner, 12, 0.6, 1.0), group(shooter, 3, 2.5, 2.0)]),
		wave([group(tank, 2, 6.0), group(kamikaze, 8, 0.9, 1.0), group(runner, 14, 0.5)]),
		wave([group(tank, 3, 5.0), group(shooter, 6, 1.5, 1.0), group(kamikaze, 8, 1.0, 2.0), group(runner, 18, 0.4)]),
	] as Array[WaveData]
	save(ws, "res://waves/waves.tres")
	quit()
