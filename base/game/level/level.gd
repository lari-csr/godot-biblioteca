extends Node2D
## Fase de demonstração: liga jogador, câmera, placar, cronômetro, inventário,
## checkpoints, pausa, save/load e telas de fim.

@export var max_lives := 3
@export var kill_y := 900.0 ## Abaixo disso o jogador perdeu uma vida (caiu no buraco).
@export var coin_points := 10
@export var gem_points := 50
@export var required_item: ItemData ## Item que abre a porta.
@export_group("Sons")
@export var music: AudioStream
@export var jump_sfx: AudioStream
@export var coin_sfx: AudioStream
@export var item_sfx: AudioStream
@export var hit_sfx: AudioStream
@export var checkpoint_sfx: AudioStream

var lives := 0
var _respawn := Vector2.ZERO
var _checkpoint: Checkpoint
var _collected: Array[String] = [] ## Caminhos dos coletáveis já pegos (para o save).
var _ended := false

@onready var player: CharacterBody2D = $Player
@onready var inventory: Inventory = $Player/Inventory
@onready var camera: ShakeCamera = $Camera
@onready var score: Score = $Score
@onready var stopwatch: Stopwatch = $Stopwatch
@onready var hud: CanvasLayer = $HUD
@onready var pause_menu: CanvasLayer = $PauseMenu
@onready var game_over: CanvasLayer = $GameOverScreen
@onready var victory: CanvasLayer = $VictoryScreen


func _ready() -> void:
	Audio.play_music(music)
	lives = max_lives
	_respawn = $Start.global_position
	player.teleport(_respawn)

	hud.inventory_bar.inventory = inventory
	score.changed.connect(hud.set_score)
	stopwatch.tick.connect(hud.set_time)
	player.jumped.connect(Audio.play_sfx.bind(jump_sfx))
	player.hurt_taken.connect(_lose_life)
	for coin in $Coins.get_children():
		coin.collected.connect(_on_coin_collected)
	for pickup: ItemPickup in $Items.get_children():
		pickup.inventory = inventory
		pickup.collected.connect(_on_item_collected)
	for cp: Checkpoint in $Checkpoints.get_children():
		cp.activated.connect(_on_checkpoint)
	$Goal.reached.connect(_on_goal_reached)
	pause_menu.save_requested.connect(_on_save_requested)
	pause_menu.load_requested.connect(_on_load_requested)
	game_over.play_again_pressed.connect(_play_again)
	victory.play_again_pressed.connect(_play_again)

	if Save.consume_load_request():
		_apply_save(Save.load_game())
	hud.set_score(score.score)
	hud.set_max_lives(max_lives)
	hud.set_lives(lives)
	hud.set_time(stopwatch.elapsed)
	camera.snap_to_target()


func _physics_process(_delta: float) -> void:
	if not _ended and player.global_position.y > kill_y:
		_lose_life()


func _lose_life() -> void:
	if _ended:
		return
	lives -= 1
	hud.set_lives(lives)
	Audio.play_sfx(hit_sfx)
	camera.shake(0.7)
	if lives <= 0:
		_end(false)
		return
	player.teleport(_respawn)
	camera.snap_to_target()
	hud.show_message("Ai!")


func _on_coin_collected(coin: Node, points: int) -> void:
	_collected.append(str(get_path_to(coin)))
	score.add(points)
	Audio.play_sfx(coin_sfx, randf_range(0.95, 1.1))


func _on_item_collected(pickup: ItemPickup, _body: Node2D) -> void:
	_collected.append(str(get_path_to(pickup)))
	if pickup.item.id == &"gem":
		score.add(gem_points)
	Audio.play_sfx(item_sfx)
	hud.show_message("Pegou: %s" % pickup.item.display_name)
	camera.shake(0.15)


func _on_checkpoint(cp: Checkpoint) -> void:
	if _checkpoint and _checkpoint != cp:
		_checkpoint.deactivate()
	_checkpoint = cp
	_respawn = cp.respawn_position
	Audio.play_sfx(checkpoint_sfx)
	# Salva automaticamente no checkpoint.
	_save_game(_respawn)
	hud.show_message("Checkpoint! Jogo salvo.")


func _on_goal_reached(_body: Node2D) -> void:
	if _ended:
		return
	if required_item and not inventory.has_item(required_item.id):
		hud.show_message("A porta está trancada. Ache a %s!" % required_item.display_name)
		return
	$Goal.open()
	_end(true)


func _end(won: bool) -> void:
	_ended = true
	pause_menu.enabled = false
	stopwatch.stop()
	Save.delete_save() # partida acabou: o "Continuar" some
	var t := stopwatch.elapsed
	var stats := "Pontos: %d\nTempo: %s" % [score.score, Stopwatch.format_time(t)]
	if won:
		var best: int = Save.get_record("best_score", 0)
		var best_time: float = Save.get_record("best_time", 0.0)
		if score.score > best:
			Save.set_record("best_score", score.score)
			stats += "\nNovo recorde de pontos!"
		if best_time <= 0.0 or t < best_time:
			Save.set_record("best_time", t)
			stats += "\nNovo recorde de tempo!"
		victory.open(stats)
	else:
		game_over.open(stats)


func _play_again() -> void:
	Save.load_requested = false
	Transition.reload_scene()


# ---------------------------------------------------------------- Save/Load
func _save_game(player_pos: Vector2) -> void:
	Save.save_game({
		"player_pos": player_pos,
		"respawn": _respawn,
		"checkpoint": str(get_path_to(_checkpoint)) if _checkpoint else "",
		"lives": lives,
		"score": score.score,
		"time": stopwatch.elapsed,
		"inventory": inventory.to_save(),
		"collected": _collected,
	})


func _apply_save(data: Dictionary) -> void:
	if data.is_empty():
		return
	lives = data.get("lives", max_lives)
	score.score = data.get("score", 0)
	stopwatch.elapsed = data.get("time", 0.0)
	inventory.from_save(data.get("inventory", []))
	for path: String in data.get("collected", []):
		var node := get_node_or_null(path)
		if node:
			node.free() # free (e não queue_free) para não ser coletado de novo neste frame
			_collected.append(path)
	var cp_path: String = data.get("checkpoint", "")
	if cp_path != "":
		_checkpoint = get_node_or_null(cp_path) as Checkpoint
		if _checkpoint:
			_checkpoint.activate(true)
	_respawn = data.get("respawn", _respawn)
	player.teleport(data.get("player_pos", _respawn))


func _on_save_requested() -> void:
	if not player.is_on_floor():
		pause_menu.show_message("Pise no chão para salvar.")
		return
	_save_game(player.global_position)
	pause_menu.show_message("Jogo salvo!")


func _on_load_requested() -> void:
	Save.load_requested = true
	Transition.reload_scene()
