extends SceneTree
# Cria os .tres: padrões de tiro, armas, itens, inimigos, chefe e o roteiro da fase.
# godot --headless --path . -s res://tools/make_resources.gd
# Atenção: sobrescreve os arquivos. Depois rode build_scenes.gd (cenas, caminhos e roteiro).

const PINK := Color(1.0, 0.3, 0.6)
const ORANGE := Color(1.0, 0.55, 0.15)
const YELLOW := Color(1.0, 0.9, 0.25)
const CYAN := Color(0.3, 0.95, 1.0)
const LIME := Color(0.6, 1.0, 0.3)
const MAGENTA := Color(0.95, 0.35, 1.0)


func save(res: Resource, path: String) -> Resource:
	var err := ResourceSaver.save(res, path)
	print(path, ": ", error_string(err))
	res.take_over_path(path)
	return res


func pattern(path: String, props: Dictionary) -> BulletPattern:
	var p := BulletPattern.new()
	for k: String in props:
		p.set(k, props[k])
	return save(p, "res://patterns/" + path + ".tres")


func make_patterns() -> void:
	var K := BulletPattern.Kind
	pattern("straight", {"kind": K.STRAIGHT, "count": 1, "speed": 120.0, "interval": 1.2, "color": ORANGE})
	pattern("straight_double", {"kind": K.STRAIGHT, "count": 2, "spacing": 14.0, "speed": 140.0, "interval": 0.9, "burst": 3, "burst_gap": 0.12, "color": ORANGE, "shape": ShotPool.Shape.RICE})
	pattern("aimed", {"kind": K.AIMED, "count": 1, "speed": 130.0, "interval": 1.4, "start_delay": 0.5, "color": PINK})
	pattern("aimed_triple", {"kind": K.AIMED, "count": 3, "spread_deg": 24.0, "speed": 120.0, "interval": 1.6, "burst": 3, "burst_gap": 0.15, "color": CYAN, "shape": ShotPool.Shape.RICE})
	pattern("fan", {"kind": K.FAN, "count": 7, "spread_deg": 80.0, "speed": 95.0, "interval": 1.1, "color": YELLOW})
	pattern("circle", {"kind": K.CIRCLE, "count": 16, "speed": 75.0, "interval": 1.6, "color": PINK})
	pattern("spiral", {"kind": K.SPIRAL, "count": 3, "spin_deg": 13.0, "speed": 90.0, "interval": 0.1, "color": CYAN, "shape": ShotPool.Shape.RICE})
	pattern("wave", {"kind": K.WAVE, "count": 3, "spacing": 18.0, "aim": true, "wave_amp": 14.0, "wave_freq": 1.2, "speed": 85.0, "interval": 1.3, "color": LIME})
	pattern("accel_circle", {"kind": K.CIRCLE, "count": 20, "speed": 25.0, "accel": 110.0, "max_speed": 230.0, "interval": 1.5, "color": ORANGE})
	pattern("curve_left", {"kind": K.CIRCLE, "count": 12, "speed": 80.0, "turn_deg": 35.0, "interval": 1.2, "color": MAGENTA})
	pattern("curve_right", {"kind": K.CIRCLE, "count": 12, "speed": 80.0, "turn_deg": -35.0, "interval": 1.2, "start_delay": 0.6, "color": PINK})
	# Do chefe.
	pattern("boss_aimed_fan", {"kind": K.AIMED, "count": 5, "spread_deg": 50.0, "speed": 140.0, "speed_step": 25.0, "interval": 1.5, "burst": 3, "burst_gap": 0.12, "color": PINK})
	pattern("boss_slow_circle", {"kind": K.CIRCLE, "count": 18, "speed": 65.0, "interval": 1.8, "start_delay": 0.9, "color": CYAN})
	pattern("boss_spiral", {"kind": K.SPIRAL, "count": 4, "spin_deg": 11.0, "speed": 85.0, "interval": 0.09, "color": MAGENTA, "shape": ShotPool.Shape.RICE})
	pattern("boss_wave", {"kind": K.WAVE, "count": 5, "spacing": 16.0, "aim": true, "wave_amp": 20.0, "wave_freq": 1.0, "speed": 90.0, "interval": 1.6, "color": LIME})
	pattern("part_aimed", {"kind": K.AIMED, "count": 1, "speed": 150.0, "interval": 0.9, "start_delay": 0.4, "color": YELLOW, "shape": ShotPool.Shape.RICE})


func weapon(path: String, props: Dictionary) -> ShipWeapon:
	var w := ShipWeapon.new()
	for k: String in props:
		w.set(k, props[k])
	return save(w, "res://weapons/" + path + ".tres")


func make_weapons() -> void:
	weapon("spread", {"name": "Espalhado", "letter": "S", "color": Color(0.55, 0.85, 1.0)})
	weapon("laser", {"name": "Laser", "letter": "L", "color": Color(0.7, 0.55, 1.0), "kind": ShipWeapon.Kind.LASER, "interval": 0.06})
	var ms: Array[int] = [2, 3, 4]
	var sp: Array[float] = [50.0, 80.0, 110.0]
	var sc: Array[float] = [0.0, 0.0, 0.0]
	weapon("missile", {"name": "Míssil", "letter": "M", "color": Color(1.0, 0.75, 0.4), "interval": 0.22,
		"shots_per_level": ms, "spread_per_level": sp, "spacing_per_level": sc, "focus_spread_scale": 0.5,
		"speed": 140.0, "accel": 700.0, "damage": 2, "homing_deg": 260.0, "shape": ShotPool.Shape.MISSILE})
	var one: Array[int] = [1]
	var zero: Array[float] = [0.0]
	weapon("helper_shot", {"name": "Ajudante", "letter": "-", "color": Color(0.6, 1.0, 0.8), "interval": 0.12,
		"shots_per_level": one, "spread_per_level": zero, "spacing_per_level": zero, "speed": 480.0})


func item(path: String, props: Dictionary) -> PowerItemData:
	var d := PowerItemData.new()
	for k: String in props:
		d.set(k, props[k])
	return save(d, "res://items/" + path + ".tres")


func make_items() -> void:
	var K := PowerItemData.Kind
	item("power", {"kind": K.POWER, "letter": "P", "color": Color(1, 0.35, 0.3)})
	var ws: Array[ShipWeapon] = [load("res://weapons/spread.tres"), load("res://weapons/laser.tres"), load("res://weapons/missile.tres")]
	item("weapon", {"kind": K.WEAPON, "letter": "W", "color": Color(0.5, 0.6, 1), "weapons": ws})
	item("bomb", {"kind": K.BOMB, "letter": "B", "color": Color(0.3, 0.85, 0.4)})
	item("wingman", {"kind": K.WINGMAN, "letter": "O", "color": Color(0.2, 0.75, 0.9)})
	item("life", {"kind": K.LIFE, "letter": "1", "color": Color(1, 0.45, 0.8), "points": 3000})


func pats(names: Array) -> Array[BulletPattern]:
	var out: Array[BulletPattern] = []
	for n: String in names:
		out.append(load("res://patterns/" + n + ".tres"))
	return out


func enemy(path: String, props: Dictionary) -> EnemyShipData:
	var d := EnemyShipData.new()
	for k: String in props:
		d.set(k, props[k])
	return save(d, "res://enemies/" + path + ".tres")


func make_enemies() -> void:
	var B := EnemyShipData.Behavior
	# Cores médias e pouco saturadas: os tiros (vivos, com miolo branco) se destacam.
	enemy("zako", {"name": "Passa reto", "hp": 2, "score": 100, "speed": 115.0, "sides": 3, "size": 9.0, "hit_radius": 8.0, "color": Color(0.55, 0.45, 0.75)})
	enemy("aimer", {"name": "Mira", "hp": 4, "score": 150, "speed": 85.0, "sides": 4, "size": 10.0, "face_player": true, "color": Color(0.35, 0.6, 0.65), "patterns": pats(["aimed"])})
	enemy("waver", {"name": "Onda", "hp": 5, "score": 200, "speed": 60.0, "sides": 5, "size": 10.0, "color": Color(0.45, 0.6, 0.4), "patterns": pats(["wave"])})
	enemy("stopper", {"name": "Para e atira (leque)", "behavior": B.STOP, "hp": 16, "score": 500, "speed": 110.0, "sides": 6, "size": 13.0, "hit_radius": 12.0, "stop_time": 3.0, "fire_only_stopped": true, "color": Color(0.7, 0.4, 0.45), "patterns": pats(["fan"])})
	# Dois padrões juntos = combinados.
	enemy("stopper_circle", {"name": "Para e atira (círculo + mira)", "behavior": B.STOP, "hp": 20, "score": 700, "speed": 110.0, "sides": 6, "size": 14.0, "hit_radius": 12.0, "stop_time": 3.5, "fire_only_stopped": true, "color": Color(0.65, 0.45, 0.3), "patterns": pats(["circle", "aimed_triple"])})
	enemy("stopper_spiral", {"name": "Para e atira (espiral)", "behavior": B.STOP, "hp": 40, "score": 1500, "speed": 90.0, "sides": 8, "size": 17.0, "hit_radius": 15.0, "stop_time": 4.5, "fire_only_stopped": true, "color": Color(0.5, 0.4, 0.7), "patterns": pats(["spiral", "accel_circle"])})
	enemy("turret", {"name": "Torreta", "behavior": B.TURRET, "hp": 10, "score": 300, "sides": 8, "size": 10.0, "hit_radius": 10.0, "contact_kills": false, "fire_until": 0.8, "color": Color(0.45, 0.45, 0.5), "patterns": pats(["aimed_triple"])})
	enemy("carrier", {"name": "Solta item", "hp": 12, "score": 400, "speed": 55.0, "sides": 4, "size": 14.0, "hit_radius": 13.0, "color": Color(0.6, 0.55, 0.3), "patterns": pats(["straight_double"]), "drop": load("res://items/power.tres")})


func make_boss() -> void:
	var phases: Array[BossPhase] = []
	var p1 := BossPhase.new()
	p1.name = "Abertura"
	p1.hp = 260
	p1.time_limit = 25.0
	p1.patterns = pats(["boss_aimed_fan", "boss_slow_circle"])
	p1.sway_amplitude = 50.0
	phases.append(p1)
	var p2 := BossPhase.new()
	p2.name = "Espiral"
	p2.hp = 300
	p2.time_limit = 25.0
	p2.patterns = pats(["boss_spiral", "boss_wave"])
	p2.sway_amplitude = 20.0
	p2.sway_speed = 0.5
	p2.parts_rate = 1.3
	phases.append(p2)
	var p3 := BossPhase.new()
	p3.name = "Fúria"
	p3.hp = 340
	p3.time_limit = 30.0
	p3.patterns = pats(["accel_circle", "curve_left", "curve_right"])
	p3.sway_amplitude = 70.0
	p3.sway_speed = 1.1
	p3.parts_rate = 1.6
	p3.bonus = 8000
	phases.append(p3)
	var b := BossData.new()
	b.name = "Fortaleza Hexa"
	b.phases = phases
	save(b, "res://boss/boss.tres")


func _init() -> void:
	make_patterns()
	make_weapons()
	make_items()
	make_enemies()
	make_boss()
	quit()
