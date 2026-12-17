extends SceneTree
# Teste rápido das mecânicas na arena de teste.
# godot --headless --path . -s res://tools/smoke_test.gd

var level: Node2D
var player: Player
var spawner: WaveSpawner
var pool: BulletPool
var effects: Effects
var hud: Hud
var oks: int = 0
var fails: int = 0


func check(cond: bool, msg: String) -> void:
	if cond:
		oks += 1
		print("  ok      ", msg)
	else:
		fails += 1
		print("  FALHOU  ", msg)


func frames(n: int) -> void:
	for i in n:
		await physics_frame


func key(code: Key) -> void:
	var e := InputEventKey.new()
	e.keycode = code
	e.physical_keycode = code
	e.pressed = true
	Input.parse_input_event(e)
	await frames(2)
	e = e.duplicate()
	e.pressed = false
	Input.parse_input_event(e)
	await frames(1)


## Para as ondas e tira os inimigos, para testar cada coisa sozinha.
func quiet() -> void:
	spawner.phase = WaveSpawner.Phase.IDLE
	for e in get_nodes_in_group("enemies"):
		e.remove_from_group("enemies")
		e.queue_free()
	pool.clear()
	await frames(2)


func spawn(path: String, pos: Vector2, props: Dictionary = {}) -> Enemy:
	var e := (load("res://enemies/enemy.tscn") as PackedScene).instantiate() as Enemy
	e.data = load(path)
	e.target = player
	e.pool = pool
	e.global_position = pos
	for k: String in props:
		e.set(k, props[k])
	level.get_node("Enemies").add_child(e)
	spawner.enemy_spawned.emit(e)  # a fase liga os efeitos
	return e


func _initialize() -> void:
	level = (load("res://level/test_arena.tscn") as PackedScene).instantiate()
	root.add_child(level)
	player = level.get_node("Player")
	spawner = level.get_node("WaveSpawner")
	pool = level.get_node("BulletPool")
	effects = level.get_node("Effects")
	hud = level.get_node("HUD")
	(level.get_node("HitStop") as HitStop).enabled = false
	await frames(3)
	var center := Vector2(480, 320)

	print("Ondas")
	var started := [0]
	spawner.wave_started.connect(func(_n: int) -> void: started[0] += 1)
	check(spawner.phase == WaveSpawner.Phase.COUNTDOWN and spawner.wave == 1, "contagem regressiva antes da onda 1")
	player.can_take_damage = false
	await frames(int((level.get("first_countdown") + 0.3) * 60))
	check(started[0] == 1, "onda 1 começa depois da contagem")
	await frames(20)
	check(spawner.get("_markers").size() > 0, "aviso no chão antes do inimigo surgir")
	await frames(int(spawner.warning_time * 60) + 5)
	check(spawner.alive_count() > 0, "inimigo surge depois do aviso")
	check(spawner.wave_set.health_mult(5) > spawner.wave_set.health_mult(1)
		and spawner.wave_set.count_mult(5) > 1.0, "dificuldade aumenta a cada onda")
	# Mata todos de uma vez para ver o fim da onda.
	var cleared := [0]
	spawner.wave_cleared.connect(func(_n: int) -> void: cleared[0] += 1)
	var guard := 0
	while cleared[0] == 0 and guard < 900:
		for e in get_nodes_in_group("enemies"):
			(e as Enemy).take_hit(999, Vector2.ZERO)
		await physics_frame
		guard += 1
	check(cleared[0] == 1, "onda acaba quando todos morrem")
	await frames(int((level.get("cleared_delay") + 0.2) * 60))
	check(hud.upgrade_menu.visible and paused, "menu de 3 melhorias abre entre ondas")
	var dmg_before := player.gun.damage_mult
	var spd_before := player.speed_mult
	var hp_before := player.health.max_health
	await key(KEY_1)
	check(not paused and (player.gun.damage_mult > dmg_before or player.speed_mult > spd_before
		or player.health.max_health > hp_before), "escolher melhoria aplica no jogador")
	check(spawner.phase == WaveSpawner.Phase.COUNTDOWN and spawner.wave == 2, "contagem para a onda 2")
	hud.debug_jump.emit(5)
	await frames(3)
	check(spawner.wave == 5 and spawner.phase == WaveSpawner.Phase.COUNTDOWN, "debug pula para a onda 5")
	await frames(70)
	check(hud.get("_wave").text == "Onda 5", "contador de onda na tela")

	print("Jogador")
	await quiet()
	player.global_position = center
	player.velocity = Vector2.ZERO
	Input.action_press("move_right")
	Input.action_press("move_down")
	await frames(40)
	var speed := player.velocity.length()
	check(speed > player.max_speed * player.speed_mult * 0.9 and speed <= player.max_speed * player.speed_mult + 0.01,
		"8 direções sem correr mais na diagonal (%.0f)" % speed)
	Input.action_release("move_right")
	Input.action_release("move_down")
	Input.action_press("aim_left", 1.0)
	await frames(2)
	check(player.using_pad and player.aim_dir.is_equal_approx(Vector2.LEFT), "mira com o analógico direito")
	Input.action_release("aim_left")
	await frames(20)
	player.global_position = center
	Input.action_press("dash")
	await frames(2)
	Input.action_release("dash")
	check(player.is_dashing(), "dash")
	player.can_take_damage = true
	var hp := player.health.current
	player.take_hit(1, Vector2.RIGHT * 200)
	check(player.health.current == hp, "sem dano durante o dash")
	await frames(20)
	player.take_hit(1, Vector2.RIGHT * 200)
	check(player.health.current == hp - 1 and player.velocity.x > 100, "dano com knockback")
	player.take_hit(1, Vector2.RIGHT * 200)
	check(player.health.current == hp - 1, "invencível logo depois do dano")
	player.health.reset()
	player.can_take_damage = false

	print("Armas")
	var gun := player.gun
	gun.select(0)
	await frames(10)
	player.using_pad = true
	player.aim_dir = Vector2.RIGHT
	var ammo := gun.ammo()
	Input.action_press("shoot")
	await frames(40)
	Input.action_release("shoot")
	var shots := ammo - gun.ammo()
	check(shots >= 2 and shots <= 4, "pistola segurando o botão respeita o intervalo (%d tiros)" % shots)
	pool.clear()
	await key(KEY_2)
	check(gun.index == 1, "tecla 2 troca para a espingarda")
	await frames(10)
	gun.try_fire(Vector2.RIGHT)
	check(pool.active_count() == gun.current().bullets_per_shot, "espingarda solta vários tiros (%d)" % pool.active_count())
	var wheel := InputEventMouseButton.new()
	wheel.button_index = MOUSE_BUTTON_WHEEL_DOWN
	wheel.pressed = true
	Input.parse_input_event(wheel)
	await frames(2)
	check(gun.index == 2, "roda do mouse troca de arma")
	gun.select(0)
	await frames(10)
	for i in 30:
		gun.try_fire(Vector2.RIGHT)
		await frames(20)
		if gun.is_reloading():
			break
	check(gun.is_reloading(), "pente vazio recarrega sozinho")
	await frames(int(gun.current().reload_time * 60) + 5)
	check(gun.ammo() == gun.current().magazine, "recarga enche o pente")
	gun.ammo_enabled = false
	await frames(20)
	gun.try_fire(Vector2.RIGHT)
	check(gun.ammo() == gun.current().magazine, "munição desligada não gasta")
	gun.ammo_enabled = true

	print("Projéteis reaproveitados")
	pool.clear()
	var nodes_before := level.get_child_count()
	for i in 1500:
		pool.fire(center, Vector2.RIGHT.rotated(i * 0.1) * 300, 1, 1, Color.WHITE)
	check(pool.active_count() == pool.capacity, "1500 tiros cabem no pool de %d (mais velhos reaproveitados)" % pool.capacity)
	var t0 := Time.get_ticks_usec()
	await frames(1)
	var ms := (Time.get_ticks_usec() - t0) / 1000.0
	check(level.get_child_count() == nodes_before, "nenhum nó criado para os tiros")
	print("    frame com %d tiros: %.1f ms" % [pool.active_count(), ms])
	await frames(120)
	check(pool.active_count() == 0, "tiros somem e voltam para o pool")

	print("Atravessar")
	var line: Array[Enemy] = []
	for i in 3:
		line.append(spawn("res://enemies/tank.tres", center + Vector2(60 + i * 40, 0)))
	await frames(2)
	gun.select(3)
	await frames(10)
	player.global_position = center
	gun.try_fire(Vector2.RIGHT)
	await frames(15)
	var all_hit := true
	for e in line:
		all_hit = all_hit and e.health.current < e.health.max_health
	check(all_hit, "tiro perfurante atravessa 3 inimigos")
	check(effects.get("_numbers").size() > 0, "números de dano")
	await quiet()

	print("Inimigos")
	var a := spawn("res://enemies/runner.tres", center + Vector2(100, 0), {"target": null})
	var b := spawn("res://enemies/runner.tres", center + Vector2(102, 1), {"target": null})
	await frames(30)
	var gap := a.global_position.distance_to(b.global_position)
	check(gap >= a.data.radius * 2.0 - 1.0, "inimigos não se empilham (%.1f px)" % gap)
	var v := a.velocity
	a.take_hit(1, Vector2.RIGHT * 300)
	check(a.velocity.x > v.x + 200, "knockback ao levar tiro")
	var mat := (a.get_node("Body") as CanvasItem).material as ShaderMaterial
	check(float(mat.get_shader_parameter("flash")) > 0.0, "inimigo pisca branco")
	await quiet()
	var runner := spawn("res://enemies/runner.tres", center + Vector2(150, 0))
	await frames(30)
	check(runner.global_position.distance_to(player.global_position) < 140, "corredor persegue")
	await quiet()
	var shooter := spawn("res://enemies/shooter.tres", center + Vector2(60, 0))
	await frames(90)
	var d := shooter.global_position.distance_to(player.global_position)
	check(d > 90, "atirador se afasta (%.0f)" % d)
	check(pool.active_count() > 0, "atirador atira")
	await quiet()
	var tank := spawn("res://enemies/tank.tres", center + Vector2(120, 0), {"health_mult": 1.0})
	await frames(2)
	check(tank.health.max_health >= 200 and tank.data.speed < 40, "tanque lento com muita vida")
	await quiet()
	player.can_take_damage = true
	player.set("_iframes", 0.0)
	player.health.reset()
	var boom := [0]
	var kami := spawn("res://enemies/kamikaze.tres", center + Vector2(80, 0))
	kami.exploded.connect(func(_e: Enemy, _r: float) -> void: boom[0] += 1)
	await frames(90)
	check(boom[0] == 1 and player.health.current < player.health.max_health, "kamikaze explode perto e machuca")
	player.can_take_damage = false
	player.health.reset()
	await quiet()

	print("Progressão")
	player.global_position = center
	player.velocity = Vector2.ZERO
	var coins := player.coins
	level.call("_drop", load("res://pickups/coin.tres"), center + Vector2(40, 0))
	await frames(60)
	check(player.coins == coins + 1, "moeda é puxada e coletada")
	player.collect(load("res://pickups/speed.tres"))
	player.velocity = Vector2.ZERO
	Input.action_press("move_right")
	await frames(40)
	Input.action_release("move_right")
	check(player.velocity.length() > player.max_speed * player.speed_mult * 1.3, "power-up de velocidade")
	player.collect(load("res://pickups/triple.tres"))
	pool.clear()
	gun.select(0)
	await frames(15)
	gun.try_fire(Vector2.RIGHT)
	check(pool.active_count() == 3, "power-up de tiro triplo")
	player.powerups["triple"] = 0.01
	await frames(3)
	check(not gun.triple_shot, "power-up acaba sozinho")

	print("Som")
	var sfx := root.get_node("Sfx")
	var heard: Array[StringName] = []
	sfx.played.connect(func(id: StringName) -> void: heard.append(id))
	gun.select(1)
	await frames(30)
	gun.try_fire(Vector2.RIGHT)
	player.collect(load("res://pickups/coin.tres"))
	gun.reload()
	await frames(2)
	for id: StringName in [&"switch", &"shot_heavy", &"coin", &"reload"]:
		check(id in heard, "toca " + id)
	var missing: Array[String] = []
	for id: String in ["shoot", "shot_pierce", "enemy_shot", "hit", "kill", "explode", "hurt", "die", "heal",
			"powerup", "dash", "reload_done", "countdown", "wave", "wave_clear", "upgrade", "game_over"]:
		if not sfx.has_sound(id):
			missing.append(id)
	check(missing.is_empty(), "todos os sons existem %s" % [missing])

	print("\n%d ok, %d falhas" % [oks, fails])
	quit(1 if fails > 0 else 0)
