extends Node2D
## Fase de demonstração: liga os sinais de tudo (pontos, efeitos, sons, debug).
## Os componentes não se conhecem; quem conecta é este script.
## A direção da rolagem é o `direction` do nó Playfield.

## Dano da bomba em cada inimigo na tela (e no chefe).
@export var bomb_damage := 30
## Pontos por tiro inimigo apagado (bomba, troca de fase do chefe).
@export var cancel_points := 10
## Segundos de aviso antes do chefe entrar.
@export var boss_warning_time := 2.5

@onready var playfield: Playfield = $Playfield
@onready var ship: Ship = $Playfield/Ship
@onready var enemy_shots: ShotPool = $Playfield/EnemyShots
@onready var player_shots: ShotPool = $Playfield/PlayerShots
@onready var fx: Explosions = $Playfield/Explosions
@onready var items: Node2D = $Playfield/Items
@onready var bosses: Node2D = $Playfield/Bosses
@onready var overlay: HitboxOverlay = $Playfield/HitboxOverlay
@onready var director: StageDirector = $Director
@onready var score: ScoreBoard = $Score
@onready var shaker: ScreenShaker = $Shaker
@onready var slowmo: SlowMotion = $SlowMotion
@onready var hud: ShmupHud = $UI/Hud
@onready var result: ResultScreen = $UI/Result

var boss: BossShip
var _ended := false


func _ready() -> void:
	Engine.time_scale = 1.0
	_layout()
	playfield.layout_changed.connect(_layout)
	director.ground_speed = ($Playfield/Hull as ScrollLayer).speed
	director.enemy_spawned.connect(_on_enemy_spawned)
	director.boss_reached.connect(_on_boss_reached)
	ship.died.connect(_on_ship_died)
	ship.game_over.connect(_on_game_over)
	ship.grazed.connect(_on_grazed)
	ship.bomb_used.connect(_on_bomb)
	ship.collected.connect(_on_collected)
	ship.respawned.connect(func() -> void: Sfx.play("respawn"))
	ship.gun.fired.connect(_on_fired)
	ship.gun.laser_hit.connect(func(_t: Node2D, p: Vector2) -> void: fx.spark(p, ship.weapon.color, 1))
	player_shots.bullet_hit.connect(_on_player_shot_hit)
	enemy_shots.cleared.connect(_on_shots_cleared)
	result.restart_requested.connect(_restart)
	overlay.visible = false
	_update_debug()


## Ajusta tudo ao tamanho da área (muda com a direção da rolagem).
func _layout() -> void:
	var r := playfield.rect()
	ship.bounds = r
	ship.position = Vector2(r.size.x / 2.0, r.size.y - 40.0)
	ship.start_position = ship.position
	enemy_shots.bounds = r
	player_shots.bounds = r
	for c in playfield.get_children():
		if c is ScrollLayer:
			(c as ScrollLayer).setup(r.size)


func _physics_process(_delta: float) -> void:
	# Bomba ativa: apaga os tiros que surgirem.
	if ship.bomb_left > 0.0:
		enemy_shots.clear(true)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("debug_invincible"):
		ship.debug_invincible = not ship.debug_invincible
		_update_debug()
	elif event.is_action_pressed("debug_boss"):
		if not director.boss_started:
			director.skip_to_boss()
			enemy_shots.clear()
			for i in items.get_children():
				i.queue_free()
	elif event.is_action_pressed("debug_hitboxes"):
		overlay.visible = not overlay.visible
		enemy_shots.show_hitboxes = overlay.visible
		player_shots.show_hitboxes = overlay.visible
		_update_debug()


func _update_debug() -> void:
	var lines := PackedStringArray()
	if ship.debug_invincible:
		lines.append("DEBUG: invencível")
	if overlay.visible:
		lines.append("DEBUG: colisões")
	hud.debug_lines = lines


# --- Inimigos ---

func _on_enemy_spawned(e: EnemyShip) -> void:
	e.killed.connect(_on_enemy_killed)
	e.damaged.connect(func(_e: EnemyShip, p: Vector2) -> void: fx.spark(p, Color(1, 0.9, 0.6), 2))


func _on_enemy_killed(e: EnemyShip) -> void:
	fx.explode(e.position, e.data.size, e.data.color.lightened(0.3))
	shaker.shake(0.12 + e.data.size * 0.01)
	Sfx.play("kill", 1.0, 0.08)
	var gained := score.add_kill(e.data.score)
	fx.text(e.position, str(gained), Color(1, 1, 0.7))
	var drop := e.drop_item()
	if drop:
		_spawn_item(drop, e.position)


func _spawn_item(data: PowerItemData, pos: Vector2) -> void:
	var it := PowerItem.new()
	it.data = data
	it.collector = ship
	it.bounds = playfield.rect()
	it.position = pos
	items.add_child(it)


# --- Nave ---

func _on_fired(w: ShipWeapon) -> void:
	match w.kind:
		ShipWeapon.Kind.LASER:
			Sfx.play("laser")
		_:
			Sfx.play("missile" if w.homing_deg > 0.0 else "shot", 1.0, 0.04)


func _on_player_shot_hit(_target: Node2D, point: Vector2, color: Color) -> void:
	fx.spark(point, color, 2)
	Sfx.play("hit")


func _on_grazed(point: Vector2) -> void:
	score.add_graze()
	fx.spark(point, Color(0.7, 0.95, 1.0), 2)
	Sfx.play("graze", 1.0, 0.1)


func _on_ship_died(_lives_left: int) -> void:
	fx.explode(ship.position, 18.0, Color(0.6, 0.85, 1.0))
	shaker.shake(0.6)
	Sfx.play("die")
	score.reset_multiplier()
	# Justo: ao morrer, os tiros somem.
	enemy_shots.clear(true)


func _on_bomb() -> void:
	Sfx.play("bomb")
	shaker.shake(0.7)
	fx.ring(ship.position, 220.0, Color(0.5, 1, 0.6), 0.6)
	fx.ring(ship.position, 140.0, Color.WHITE, 0.4)
	enemy_shots.clear(true)
	for n in get_tree().get_nodes_in_group(&"shmup_enemy"):
		if n.call(&"can_be_hit"):
			n.call(&"take_hit", bomb_damage, playfield.to_local((n as Node2D).global_position))


func _on_shots_cleared(points: PackedVector2Array) -> void:
	for i in points.size():
		if i % 3 == 0:  # nem toda bala vira faísca (economia)
			fx.spark(points[i], Color(0.6, 1, 0.7), 1)
	score.add(points.size() * cancel_points, false)


func _on_collected(item: PowerItemData, weapon: ShipWeapon, useful: bool) -> void:
	var label := item.letter
	if weapon:
		label = weapon.name
		Sfx.play("weapon")
	elif useful:
		Sfx.play("powerup")
	else:
		Sfx.play("item")
	if not useful:
		label = str(score.add(item.points))
	elif item.kind == PowerItemData.Kind.POWER:
		label = "NÍVEL %d" % ship.level
	fx.text(ship.position + Vector2(0, -16), label, item.color.lightened(0.4))


# --- Chefe ---

func _on_boss_reached(scene: PackedScene) -> void:
	hud.warning(boss_warning_time)
	Sfx.play("alarm")
	await get_tree().create_timer(boss_warning_time, false).timeout
	if _ended:
		return
	boss = scene.instantiate() as BossShip
	boss.target = ship
	boss.pool = enemy_shots
	boss.bounds = playfield.rect()
	boss.phase_started.connect(_on_boss_phase_started)
	boss.phase_ended.connect(_on_boss_phase_ended)
	boss.damaged.connect(_on_boss_damaged)
	boss.part_destroyed.connect(_on_part_destroyed)
	boss.defeated.connect(_on_boss_defeated)
	boss.dying_blast.connect(func(p: Vector2, s: float) -> void:
		fx.explode(p, s, Color(1, 0.5, 0.3))
		Sfx.play("explode", 1.0, 0.15))
	boss.finished.connect(_on_boss_finished)
	bosses.add_child(boss)
	for part in boss.parts:
		part.damaged.connect(func(_p: BossPart, point: Vector2) -> void: fx.spark(point, Color(1, 0.9, 0.6), 2))
	hud.boss = boss


func _on_boss_phase_started(index: int, phase: BossPhase) -> void:
	hud.show_message("FASE %d: %s" % [index + 1, phase.name], 1.6)
	Sfx.play("phase")


func _on_boss_phase_ended(_index: int, timed_out: bool, bonus: int) -> void:
	enemy_shots.clear(true)
	if timed_out:
		hud.show_message("TEMPO ESGOTADO", 1.4)
	else:
		score.add(bonus, false)
		hud.show_message("BÔNUS %d" % bonus, 1.4)
	shaker.shake(0.35)


func _on_boss_damaged(point: Vector2) -> void:
	fx.spark(point, Color(1, 0.9, 0.6), 1)


func _on_part_destroyed(part: BossPart) -> void:
	var pos := playfield.to_local(part.global_position)
	fx.explode(pos, 16.0, Color(1, 0.6, 0.3))
	shaker.shake(0.45)
	Sfx.play("part_break")
	fx.text(pos, str(score.add_kill(part.score)), Color(1, 1, 0.7))


func _on_boss_defeated(b: BossShip) -> void:
	_ended = true
	director.running = false
	# Câmera lenta curta, tremor forte e a tela limpa.
	slowmo.play(0.25, 1.4)
	shaker.shake(1.0)
	enemy_shots.clear(true)
	fx.explode(b.position, 30.0, Color(1, 0.8, 0.4))
	Sfx.play("big_explode")
	fx.text(b.position, str(score.add(b.data.score)), Color(1, 1, 0.6))


func _on_boss_finished() -> void:
	shaker.shake(0.8)
	Sfx.play("big_explode")
	await get_tree().create_timer(1.5).timeout
	_show_result("FASE COMPLETA")


func _on_game_over() -> void:
	_ended = true
	director.running = false
	await get_tree().create_timer(1.5).timeout
	_show_result("FIM DE JOGO")


func _show_result(title: String) -> void:
	ship.controls_enabled = false
	ship.gun.firing = false
	score.save_record()
	Sfx.play("result" if title == "FASE COMPLETA" else "game_over")
	result.show_result(title, score.score, score.grazes, ship.lives, score.record, score.beat_record)


func _restart() -> void:
	Engine.time_scale = 1.0
	get_tree().reload_current_scene()
