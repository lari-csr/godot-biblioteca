extends Node3D
## Fase de teste: respawn (queda ou morte), botão que solta caixa,
## armadilha que faz chover caixas e tecla para pular horas.
## Também liga os sons (Sfx), a pausa, o save (SaveGame) e a navegação que se refaz.

@export var player: Player3D
@export var spawn: Marker3D
@export var kill_height := -15.0
@export var hud: Node  ## precisa ter show_message(text)
@export var day_night: DayNight
@export var crate_scene: PackedScene
@export var crate_spawn: Marker3D  ## onde o botão solta caixas
@export var rain_point: Marker3D  ## centro da chuva de caixas
@export var max_spawned := 12
@export var nav_rebaker: NavRebaker  ## opcional: refaz a navegação quando porta/caixa mexe
@export var pause_menu: PauseMenu  ## opcional

var _spawned: Array[Node3D] = []
var _quiet := false  ## sem som enquanto carrega o save


func _ready() -> void:
	if player and player.health:
		player.health.died.connect(_on_player_died)
	_connect_sounds()
	for d in find_children("*", "Door3D", true, false):
		var door := d as Door3D
		door.opened.connect(_redo_navigation.bind(door.duration))
		door.closed.connect(_redo_navigation.bind(door.duration))
	if pause_menu:
		pause_menu.save_requested.connect(save_game)
		pause_menu.load_requested.connect(load_game)
		pause_menu.has_save_check = SaveGame.has_save
		pause_menu.paused_changed.connect(func(_on: bool) -> void: _snd(&"pause"))
	var pending := SaveGame.take_pending()
	if not pending.is_empty():
		_apply_save.call_deferred(pending)


func _physics_process(_delta: float) -> void:
	if player and spawn and player.global_position.y < kill_height:
		_respawn()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("skip_time") and day_night:
		day_night.skip_hours(3.0)
		_snd(&"time")
		_message("Hora: " + day_night.clock_text())


func spawn_crate() -> void:
	if crate_scene and crate_spawn:
		_add_crate(crate_spawn.global_position)
		_snd(&"crate", crate_spawn.global_position)
		_message("Caixa nova!")


func _on_trap_triggered(_body: Node3D) -> void:
	_message("Armadilha! Chuva de caixas")
	_snd(&"trap")
	for i in 5:
		var off := Vector3(randf_range(-2, 2), i * 0.8, randf_range(-2, 2))
		_add_crate(rain_point.global_position + off)


func _on_quake_triggered(_body: Node3D) -> void:
	_message("Terremoto!")
	_snd(&"quake")
	if player and player.camera_rig:
		player.camera_rig.shake(1.0)


func _on_enemy_died() -> void:
	_message("Inimigo derrotado")


func _add_crate(pos: Vector3) -> void:
	var c := crate_scene.instantiate() as Node3D
	add_child(c)
	c.global_position = pos
	_spawned.append(c)
	while _spawned.size() > max_spawned:  # não acumula caixas para sempre
		var old: Node3D = _spawned.pop_front()
		if is_instance_valid(old):
			old.queue_free()


func _on_player_died() -> void:
	_message("Você caiu! De volta ao início")
	_respawn()


func _respawn() -> void:
	player.global_position = spawn.global_position
	player.velocity = Vector3.ZERO
	if player.health:
		player.health.reset()


func _message(text: String) -> void:
	if hud and hud.has_method("show_message"):
		hud.show_message(text)


## Porta mexeu: refaz a navegação quando ela parar.
func _redo_navigation(wait: float) -> void:
	if nav_rebaker:
		nav_rebaker.request(wait + 0.05)


# --- Som (só a fase chama o Sfx; os objetos só emitem sinais) ---

## Toca um som; com posição, é som 3D (mais baixo longe da câmera).
func _snd(id: StringName, pos: Variant = null, pitch := 1.0, random_pitch := 0.1) -> void:
	if _quiet:
		return
	if pos is Vector3:
		Sfx.play_at(id, pos, pitch, random_pitch)
	else:
		Sfx.play(id, pitch, random_pitch)


func _connect_sounds() -> void:
	if player:
		player.jumped.connect(func() -> void: _snd(&"jump"))
		player.landed.connect(func() -> void: _snd(&"land"))
		player.footstep.connect(func() -> void: _snd(&"step", null, 1.0, 0.2))
		player.attacked.connect(func() -> void: _snd(&"swing"))
		if player.health:
			player.health.damaged.connect(func(_a: int, _s: Node) -> void: _snd(&"hurt"))
			player.health.died.connect(func() -> void: _snd(&"die"))
		if player.hitbox:
			player.hitbox.hit.connect(func(h: Hurtbox) -> void: _snd(&"hit", h.global_position))
		if player.interactor:
			player.interactor.picked.connect(func(_b: RigidBody3D) -> void: _snd(&"pick"))
			player.interactor.dropped.connect(func(_b: RigidBody3D) -> void: _snd(&"drop"))
			player.interactor.thrown.connect(func(_b: RigidBody3D) -> void: _snd(&"throw"))
		if player.camera_rig:
			player.camera_rig.view_changed.connect(func(_fp: bool) -> void: _snd(&"view"))
	for n in find_children("*", "", true, false):
		var at := func() -> Vector3: return (n as Node3D).global_position
		if n is Door3D:
			n.opened.connect(func() -> void: _snd(&"door_open", at.call()))
			n.closed.connect(func() -> void: _snd(&"door_close", at.call()))
		elif n is Lever:
			n.toggled.connect(func(on: bool) -> void: _snd(&"lever", at.call(), 1.2 if on else 0.9))
		elif n is WallButton:
			n.pressed.connect(func() -> void: _snd(&"button", at.call()))
		elif n is PressurePlate:
			n.changed.connect(func(on: bool) -> void: _snd(&"plate", at.call(), 1.0 if on else 0.8))
		elif n is Torch and n.interactable:
			n.interactable.interacted.connect(func(_by: Node) -> void: _snd(&"torch", at.call()))
		elif n is Enemy3D:
			n.state_changed.connect(_on_enemy_state.bind(n))
			n.jumped.connect(func() -> void: _snd(&"enemy_jump", at.call()))
			n.died.connect(func() -> void: _snd(&"enemy_die", at.call()))


func _on_enemy_state(s: Enemy3D.State, e: Enemy3D) -> void:
	if s == Enemy3D.State.CHASE and is_instance_valid(e):
		_snd(&"enemy_alert", e.global_position)


# --- Save (o autoload SaveGame só lê e grava o arquivo) ---

## Junta o estado de tudo que tem save_state(), dos corpos e das caixas criadas.
func save_game() -> void:
	var nodes := {}
	for n in find_children("*", "", true, false):
		if n.has_method("save_state"):
			nodes[str(get_path_to(n))] = n.call("save_state")
	var bodies := {}
	var crates: Array[Transform3D] = []
	for b in find_children("*", "RigidBody3D", true, false):
		if _spawned.has(b):
			crates.append((b as Node3D).global_transform)
		else:
			bodies[str(get_path_to(b))] = (b as Node3D).global_transform
	var ok := SaveGame.write({"version": 1, "scene": scene_file_path, "nodes": nodes,
		"bodies": bodies, "crates": crates})
	_snd(&"save" if ok else &"hurt")
	var text := "Jogo salvo" if ok else "Não deu para salvar"
	_message(text)
	if pause_menu:
		pause_menu.set_note(text)


## Carrega abrindo a cena de novo: assim volta até inimigo já derrotado.
func load_game() -> void:
	if not SaveGame.has_save():
		if pause_menu:
			pause_menu.set_note("Nenhum jogo salvo")
		return
	get_tree().paused = false
	SaveGame.continue_game()


func _apply_save(d: Dictionary) -> void:
	_quiet = true
	var nodes: Dictionary = d.get("nodes", {})
	for path: String in nodes:
		var n := get_node_or_null(path)
		if n and n.has_method("load_state"):
			n.call("load_state", nodes[path])
	var bodies: Dictionary = d.get("bodies", {})
	for path: String in bodies:
		var b := get_node_or_null(path) as RigidBody3D
		if b:
			b.global_transform = bodies[path]
			b.linear_velocity = Vector3.ZERO
			b.angular_velocity = Vector3.ZERO
	for t: Variant in d.get("crates", []):
		if t is Transform3D:
			_add_crate((t as Transform3D).origin)
			_spawned[-1].global_transform = t
	if nav_rebaker:
		nav_rebaker.request()
	await get_tree().physics_frame
	await get_tree().physics_frame
	_quiet = false
	_message("Jogo carregado")

