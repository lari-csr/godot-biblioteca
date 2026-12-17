extends SceneTree
# Teste rápido de todas as mecânicas na fase de teste.
# godot --headless --path . -s res://tools/smoke_test.gd

var level: Node2D
var player: Player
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


func act(action: String, pressed: bool) -> void:
	var e := InputEventAction.new()
	e.action = action
	e.pressed = pressed
	Input.parse_input_event(e)


func tap(action: String) -> void:
	act(action, true)
	await frames(2)
	act(action, false)
	await frames(2)


func key(code: Key) -> void:
	var e := InputEventKey.new()
	e.keycode = code
	e.pressed = true
	Input.parse_input_event(e)
	await frames(2)


func tile(x: float, y: float) -> Vector2:
	return Vector2(x * 16 + 8, y * 16 + 8)


## Leva o jogador até um tile e espera a troca de sala terminar.
func teleport(x: float, y: float, face: Vector2 = Vector2.DOWN) -> void:
	player.global_position = tile(x, y)
	player.velocity = Vector2.ZERO
	player.facing = face
	await frames(3)
	while level.get("_changing"):
		await physics_frame
	player.global_position = tile(x, y)
	player.respawn_point = tile(x, y)
	player.facing = face
	await frames(3)


func world_nodes(type: String) -> Array[Node]:
	return level.get_node("World").find_children("*", type, false, false)


func find_at(path_contains: String, x: float, y: float) -> Node2D:
	for n in level.get_node("World").get_children() + level.get_node("FloorObjects").get_children():
		var n2 := n as Node2D
		if n2 and n2.scene_file_path.contains(path_contains) and n2.global_position.distance_to(tile(x, y)) < 4:
			return n2
	return null


func _initialize() -> void:
	level = (load("res://level/test_level.tscn") as PackedScene).instantiate()
	root.add_child(level)
	player = level.get_node("World/Player")
	hud = level.get_node("HUD")
	# Inimigos andam: pega as referências antes do primeiro frame.
	var enemy := find_at("enemy", 40, 28) as Enemy
	var shooter := find_at("shooter", 68, 40) as Enemy
	# Guarda os sons que tocaram (conferidos no fim).
	var sfx := root.get_node("Sfx")
	var heard: Dictionary = {}
	sfx.played.connect(func(id: StringName) -> void: heard[id] = true)
	await frames(5)

	print("Jogador")
	await teleport(8, 11)
	act("move_right", true)
	act("move_down", true)
	await frames(40)
	var speed := player.velocity.length()
	check(speed > player.max_speed * 0.9 and speed <= player.max_speed + 0.01, "8 direções sem correr mais na diagonal (%.1f)" % speed)
	check(player.state == Player.State.WALK, "estado andando")
	check(player.facing.is_equal_approx(Vector2(1, 1).normalized()), "olha na diagonal")
	act("move_right", false)
	act("move_down", false)
	await frames(30)
	check(player.state == Player.State.IDLE, "estado parado")
	act("dodge", true)
	await frames(2)
	act("dodge", false)
	check(player.state == Player.State.DODGE and level.get_node("World/Player/Hurtbox").invincible, "esquiva invencível")
	await frames(30)

	print("Interagir")
	await teleport(4, 9, Vector2.UP)
	var sign_post := find_at("sign_post", 4, 8)
	check(sign_post.get_node("Interactable").get("_prompt").visible, "aviso do botão aparece perto da placa")
	await tap("interact")
	check(hud.is_dialog_open() and paused, "placa abre a caixa de texto e pausa")
	await tap("interact")
	await frames(10)
	check(not hud.is_dialog_open() and not paused, "caixa de texto fecha")
	var chest := find_at("chest", 100, 8)
	await teleport(100, 9, Vector2.UP)
	await tap("interact")
	check(player.coins == 5 and chest.get("is_open"), "baú abre e dá 5 moedas")

	print("Ataque e sensação")
	var dummy := find_at("enemy", 62, 7) as Enemy
	var landed := [0]
	player.hit_landed.connect(func() -> void: landed[0] += 1)
	await teleport(60.6, 7, Vector2.RIGHT)
	var hp := dummy.health.current
	await tap("attack")
	await frames(3)
	check(dummy.health.current == hp - 1, "ataque tira vida do inimigo")
	check(landed[0] == 1, "golpe avisa hit_landed (hit stop e tremor)")
	var mat := (dummy.get_node("Body") as CanvasItem).material as ShaderMaterial
	check(mat and float(mat.get_shader_parameter("flash")) > 0.0, "inimigo pisca branco")
	await frames(40)
	var pot := find_at("pot", 46, 4)
	await teleport(46, 5.2, Vector2.UP)
	await tap("attack")
	await frames(5)
	check(not is_instance_valid(pot), "vaso quebra")

	print("Dano")
	var hp_before := player.health.current
	await teleport(62, 15.4)
	await frames(5)
	check(player.health.current == hp_before - 1, "inimigo encostando tira 1 coração")
	check(player.state == Player.State.HURT, "estado levando dano com knockback")
	await frames(20)
	check(player.health.current == hp_before - 1, "invencível logo depois do dano")
	player.health.reset()
	await frames(60)

	print("Caixa, botão, chave e porta")
	await teleport(100, 26)
	check(str(level.get("_room").get("title")).begins_with("4."), "trocou para a sala 4 pela borda")
	var crate := find_at("crate", 94, 30)
	var button := find_at("floor_button", 90, 30)
	var door_a := level.get_node("World/DoorA")
	await teleport(95.6, 30, Vector2.LEFT)
	act("move_left", true)
	var guard := 0
	while crate.global_position.x > button.global_position.x + 1 and guard < 600:
		await physics_frame
		guard += 1
	act("move_left", false)
	await frames(20)
	check(absf(crate.global_position.x - button.global_position.x) < 1, "caixa empurrada até o botão (%s -> %s, %d frames)" % [crate.global_position, button.global_position, guard])
	check(button.get("is_pressed") and door_a.get("is_open"), "botão abre a porta")
	await teleport(100, 43, Vector2.UP)
	await tap("interact")
	check(player.keys == 1, "baú dá a chave")
	var door_b := level.get_node("World/DoorB")
	await teleport(82, 34, Vector2.LEFT)
	await tap("interact")
	check(door_b.get("is_open") and player.keys == 0, "chave abre a porta trancada")

	print("Inimigos")
	player.can_take_damage = false
	await teleport(enemy.global_position.x / 16.0 - 3.5, enemy.global_position.y / 16.0 - 0.5)
	await frames(20)
	check(enemy.state == Enemy.State.CHASE, "vê o jogador e persegue")
	check(enemy.get_node("NavigationAgent2D").get_current_navigation_path().size() > 0, "caminho do NavigationAgent2D")
	var shots := [0]
	level.get_node("World").child_entered_tree.connect(func(n: Node) -> void:
		if n is Projectile: shots[0] += 1)
	await teleport(shooter.global_position.x / 16.0 - 6.5, shooter.global_position.y / 16.0 - 0.5)
	await frames(150)
	check(shots[0] > 0, "atirador atira")
	await teleport(4, 26)
	await frames(int((enemy.give_up_time + 0.6) * 60))
	check(enemy.state == Enemy.State.RETURN or enemy.state == Enemy.State.PATROL, "desiste e volta")
	check(is_instance_valid(shooter), "atirador continua vivo")
	# Do outro lado da saída da sala 5, sem parede no meio: não pode perseguir.
	await teleport(20, 47)
	enemy.global_position = tile(20, 43)
	enemy.velocity = Vector2.ZERO
	await frames(20)
	check(enemy.state != Enemy.State.CHASE and enemy.global_position.y < tile(0, 45).y, "não persegue fora da própria sala")
	player.can_take_damage = true

	print("Buraco")
	var oy6 := 46
	await teleport(20, 47)
	player.health.reset()
	var back := player.respawn_point
	player.global_position = tile(8, 52)
	await frames(50)
	check(player.global_position.distance_to(back) < 1 and player.health.current == player.health.max_health - 1, "cai, perde 1 coração e volta ao início da sala")

	var map := (level.get_node("Navigation") as NavigationRegion2D).get_navigation_map()
	var path := NavigationServer2D.map_get_path(map, tile(8, oy6 + 11), tile(8, oy6 + 2), true)
	var pit_rect := Rect2(tile(1, oy6 + 4) - Vector2(8, 8), Vector2(15 * 16, 6 * 16))
	var crosses := false
	for pt in path:
		crosses = crosses or pit_rect.has_point(pt)
	check(path.size() > 2 and not crosses, "caminho dos inimigos desvia do buraco")
	var faller := (load("res://enemy/enemy.tscn") as PackedScene).instantiate() as Enemy
	faller.can_see = false
	faller.position = tile(8, oy6 + 6)
	level.get_node("World").add_child(faller)
	await frames(40)
	check(not is_instance_valid(faller), "inimigo empurrado para o buraco cai")

	print("Iluminação")
	await teleport(43, 57)
	var cm := level.get_node("CanvasModulate") as CanvasModulate
	await frames(30)
	check(cm.color.is_equal_approx(level.get("dark_color")) and player.light_on, "sala escura com luz no jogador")
	await key(KEY_6)
	check(cm.color == Color.WHITE, "tecla 6 desliga a iluminação")
	await key(KEY_6)

	print("Som")
	for id in [&"dodge", &"swing", &"hit", &"chest", &"coin", &"room"]:
		check(heard.has(id), "tocou o som " + id)
	check(sfx.has_sound(&"boss_roar") and sfx.has_sound(&"alert"), "sons do chefe e da furtividade existem")

	print("Morte")
	player.set("_iframes", 0.0)
	player.health.damage(player.health.current - 1)
	player.take_damage(1, player.global_position, 0)
	await frames(40)
	check(player.health.current == player.health.max_health, "morre e renasce com vida cheia")
	check(heard.has(&"hurt") and heard.has(&"die"), "tocou dano e morte")

	print("\n%d ok, %d falhas" % [oks, fails])
	quit(1 if fails > 0 else 0)
