extends Node2D
## Fase de teste: conta moedas, guarda o último checkpoint, faz o jogador renascer
## tem atalhos (1 a 0) para ligar e desligar habilidades do jogador
## e toca os sons (autoload Sfx) a partir dos sinais.

@export var player: Player
@export var camera: LookAheadCamera
@export var hud: CanvasLayer
@export var tiles: TileMapLayer
@export var respawn_delay := 0.6
@export var fall_margin := 200.0 ## Cair essa distância abaixo da fase mata.

## [propriedade do Player, nome na tela]
const TOGGLES: Array[Array] = [
	["use_acceleration", "Aceleração"],
	["variable_jump", "Pulo variável"],
	["coyote_enabled", "Coyote time"],
	["buffer_enabled", "Jump buffer"],
	["heavy_fall", "Queda mais pesada"],
	["double_jump_enabled", "Pulo duplo"],
	["wall_enabled", "Parede"],
	["dash_enabled", "Dash"],
	["squash_stretch", "Esticar/achatar"],
	["landing_dust", "Poeira"],
]

var coins := 0
var total_coins := 0
var _respawn := Vector2.ZERO
var _checkpoint: Checkpoint
var _kill_y := INF
var _bosses: Array[Node] = []


func _ready() -> void:
	_respawn = player.global_position
	player.died.connect(_on_player_died)
	_connect_sounds()
	for cp: Checkpoint in get_tree().get_nodes_in_group("checkpoint"):
		cp.activated.connect(_on_checkpoint_activated)
	for coin: Node in get_tree().get_nodes_in_group("coin"):
		total_coins += 1
		coin.connect("collected", _on_coin_collected)
	if tiles:
		var rect := tiles.get_used_rect()
		_kill_y = tiles.to_global(tiles.map_to_local(rect.end)).y + fall_margin
	hud.call("set_coins", coins, total_coins)
	_refresh_abilities()


func _physics_process(_delta: float) -> void:
	if player.global_position.y > _kill_y:
		player.die()


func _unhandled_input(event: InputEvent) -> void:
	var key := event as InputEventKey
	if key == null or not key.pressed or key.echo:
		return
	var code := key.physical_keycode
	if code >= KEY_1 and code <= KEY_9:
		_toggle(code - KEY_1)
	elif code == KEY_0:
		_toggle(9)
	elif code == KEY_R:
		player.die()


func _toggle(index: int) -> void:
	var prop: String = TOGGLES[index][0]
	player.set(prop, not player.get(prop))
	Sfx.play("toggle", 1.2 if player.get(prop) else 0.8)
	_refresh_abilities()


func _refresh_abilities() -> void:
	var lines: PackedStringArray = ["Habilidades (teclas):"]
	for i in TOGGLES.size():
		var on: bool = player.get(TOGGLES[i][0])
		lines.append("[%d] %s: %s" % [(i + 1) % 10, TOGGLES[i][1], "ON" if on else "off"])
	hud.call("set_abilities", "\n".join(lines))


func _on_coin_collected(_coin: Node, value: int) -> void:
	coins += value
	hud.call("set_coins", coins, total_coins)
	Sfx.play("coin", 1.0, 0.05)


func _on_checkpoint_activated(cp: Checkpoint) -> void:
	if _checkpoint != cp:
		Sfx.play("checkpoint")
	if _checkpoint and _checkpoint != cp:
		_checkpoint.deactivate()
	_checkpoint = cp
	_respawn = cp.respawn_position


func _on_player_died() -> void:
	Sfx.play("die")
	for boss in _bosses:
		if is_instance_valid(boss) and boss.call("is_active"):
			hud.call("hide_boss")
	await get_tree().create_timer(respawn_delay).timeout
	for boss in _bosses:  # chefe volta ao começo
		if is_instance_valid(boss):
			boss.call("reset")
	player.respawn(_respawn)
	Sfx.play("respawn")


# --- Sons ---

func _on_player_jumped() -> void:
	match player.last_jump_kind:
		&"air":
			Sfx.play("double_jump")
		&"wall":
			Sfx.play("wall_jump")
		_:
			Sfx.play("jump", 1.0, 0.05)


func _connect_sounds() -> void:
	player.jumped.connect(_on_player_jumped)
	player.landed.connect(func(impact: float) -> void:
		if impact > 200.0:
			Sfx.play("land", clampf(1.4 - impact / 2000.0, 0.7, 1.3)))
	player.state_changed.connect(func(_old: Player.State, new: Player.State) -> void:
		if new == Player.State.DASH:
			Sfx.play("dash"))
	# objetos sem class_name: liga pelo nome do sinal
	for n in find_children("*", "", true, false):
		if n.has_signal("bounced"):
			n.connect("bounced", func(_b: Node2D) -> void: Sfx.play("spring", 1.0, 0.05))
		if n.has_signal("defeated"):
			n.connect("defeated", func() -> void: Sfx.play("stomp"))
		if n.has_signal("fell"):
			n.connect("fell", func() -> void: Sfx.play("crumble"))
		if n.has_signal("fired"):  # atirador e chefe
			n.connect("fired", func(_p: Node2D) -> void: Sfx.play("enemy_shot", 1.0, 0.1))
		if n.has_signal("phase_changed"):
			_connect_boss(n)


func _connect_boss(boss: Node) -> void:
	_bosses.append(boss)
	boss.connect("woke", func() -> void:
		Sfx.play("boss_roar")
		hud.call("show_boss", "Rei Gosma", boss.get("health"), boss.get("max_health")))
	boss.connect("health_changed", func(c: int, m: int) -> void: hud.call("set_boss_health", c, m))
	boss.connect("hurt", func() -> void: Sfx.play("boss_hit"))
	boss.connect("phase_changed", func(ph: int) -> void:
		if ph > 1:
			Sfx.play("boss_roar", 1.2)
			hud.call("show_message", "Fase %d!" % ph))
	boss.connect("warned", func() -> void: Sfx.play("toggle", 0.6))
	boss.connect("slammed", func() -> void: Sfx.play("land", 0.6))
	boss.connect("defeated", func() -> void:
		Sfx.play("boss_die")
		hud.call("hide_boss")
		hud.call("show_message", "Chefe derrotado!")
		get_tree().create_timer(0.8).timeout.connect(func() -> void: Sfx.play("win")))
