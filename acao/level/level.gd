extends Node2D
## Arena de teste: liga as ondas, os efeitos (hit stop, tremor, partículas,
## números), os sons (autoload Sfx), os itens soltos pelos inimigos,
## a escolha de melhoria e o HUD.

@export_group("Sensação")
@export var hit_stop_on_hit: float = 0.025
@export var hit_stop_on_kill: float = 0.06
@export var hit_stop_on_hurt: float = 0.12
@export var shake_on_hit: float = 1.2
@export var shake_on_kill: float = 3.0
@export var shake_on_hurt: float = 6.0
@export var shake_on_explosion: float = 7.0

@export_group("Itens")
@export var pickup_scene: PackedScene
@export var coin: PickupData
## Sorteados quando um inimigo solta power-up.
@export var powerups: Array[PickupData] = []

@export_group("Ondas")
@export var first_countdown: float = 3.0
## Tempo mostrando "onda completa" antes das melhorias.
@export var cleared_delay: float = 1.0

@onready var arena: Arena = $Arena
@onready var player: Player = $Player
@onready var spawner: WaveSpawner = $WaveSpawner
@onready var pool: BulletPool = $BulletPool
@onready var effects: Effects = $Effects
@onready var camera: AimCamera = $AimCamera
@onready var crosshair: Crosshair = $Crosshair
@onready var hit_stop: HitStop = $HitStop
@onready var hud: Hud = $HUD
@onready var pickups: Node2D = $Pickups


func _ready() -> void:
	var r := Rect2(arena.global_position, arena.size)
	camera.limit_left = int(r.position.x)
	camera.limit_top = int(r.position.y)
	camera.limit_right = int(r.end.x)
	camera.limit_bottom = int(r.end.y)
	spawner.spawn_area = arena.inner_rect().grow(-20)
	player.gun.pool = pool

	spawner.countdown_changed.connect(_on_countdown)
	spawner.wave_started.connect(_on_wave_started)
	spawner.wave_cleared.connect(_on_wave_cleared)
	spawner.enemy_spawned.connect(_on_enemy_spawned)
	pool.impact.connect(_on_impact)
	player.hurt.connect(_on_player_hurt)
	player.died.connect(_on_player_died)
	player.health_changed.connect(hud.set_health)
	player.coins_changed.connect(hud.set_coins)
	player.powerups_changed.connect(func() -> void: hud.set_powerups(player.powerups))
	var gun := player.gun
	gun.weapon_changed.connect(func(_w: WeaponData, i: int) -> void: hud.set_weapons(gun.weapons, i))
	gun.fired.connect(func(w: WeaponData, dir: Vector2) -> void:
		Sfx.play(w.sound, w.sound_pitch, 0.06)
		camera.shake(w.shake)
		effects.burst(gun.global_position, w.color, 3, 90.0, dir, 40.0, 1.5))
	gun.reload_started.connect(func(_t: float) -> void: Sfx.play("reload"))
	gun.reload_finished.connect(func() -> void: Sfx.play("reload_done"))
	gun.weapon_changed.connect(func(_w: WeaponData, _i: int) -> void: Sfx.play("switch"))
	player.dashed.connect(func() -> void: Sfx.play("dash"))
	player.collected.connect(_on_collected)
	hud.upgrade_menu.chosen.connect(_on_upgrade_chosen)
	hud.debug_jump.connect(_on_debug_jump)
	hud.restart_requested.connect(func() -> void: get_tree().reload_current_scene())

	hud.set_health(player.health.current, player.health.max_health)
	hud.set_coins(player.coins)
	hud.set_weapons(gun.weapons, gun.index)
	hud.set_wave(1)
	spawner.start_countdown(1, first_countdown)


func _process(_delta: float) -> void:
	var gun := player.gun
	var w := gun.current()
	hud.set_ammo(gun.ammo(), w.magazine if w else 0, gun.reload_progress(), gun.ammo_enabled)
	crosshair.reload_progress = gun.reload_progress()
	if spawner.phase == WaveSpawner.Phase.SPAWNING:
		hud.set_remaining(spawner.remaining())
	if not player.powerups.is_empty():
		hud.set_powerups(player.powerups)


# --- Ondas ---

func _on_countdown(wave: int, seconds: int) -> void:
	hud.set_wave(wave)
	hud.show_countdown(wave, seconds)
	if seconds > 0:
		Sfx.play("countdown", 1.0 if seconds > 1 else 1.5)


func _on_wave_started(wave: int) -> void:
	hud.hide_countdown()
	hud.set_wave(wave)
	hud.flash_message("Onda %d!" % wave, 0.8)
	Sfx.play("wave")


func _on_wave_cleared(wave: int) -> void:
	hud.set_remaining(0)
	hud.flash_message("Onda %d completa!" % wave)
	Sfx.play("wave_clear")
	await get_tree().create_timer(cleared_delay).timeout
	if spawner.phase == WaveSpawner.Phase.IDLE and not player.health.is_dead():
		hud.upgrade_menu.open()


func _on_upgrade_chosen(up: UpgradeData) -> void:
	player.apply_upgrade(up)
	Sfx.play("upgrade")
	hud.flash_message("+ " + up.title)
	spawner.start_countdown()


func _on_debug_jump(wave: int) -> void:
	pool.clear()
	effects.clear()
	for p in pickups.get_children():
		p.queue_free()
	player.gun.refill()
	spawner.jump_to(wave)


# --- Inimigos ---

func _on_enemy_spawned(e: Enemy) -> void:
	e.damaged.connect(_on_enemy_damaged)
	e.died.connect(_on_enemy_died)
	e.exploded.connect(_on_enemy_exploded)
	e.gun.fired.connect(func(w: WeaponData, _d: Vector2) -> void: Sfx.play(w.sound, w.sound_pitch, 0.1))
	effects.burst(e.global_position, e.data.color, 10, 90.0)


func _on_enemy_damaged(e: Enemy, amount: int, point: Vector2) -> void:
	effects.number(point, amount)
	Sfx.play("hit", 1.0, 0.15)
	effects.burst(point, e.data.color.lightened(0.3), 5, 110.0)
	hit_stop.stop(hit_stop_on_hit)
	camera.shake(shake_on_hit)


func _on_enemy_died(e: Enemy) -> void:
	var pos := e.global_position
	effects.burst(pos, e.data.color, 22, 170.0, Vector2.ZERO, 0.0, 3.0)
	effects.burst(pos, Color.WHITE, 8, 120.0)
	hit_stop.stop(hit_stop_on_kill, true)
	Sfx.play("kill", 1.0, 0.1)
	camera.shake(shake_on_kill)
	for i in randi_range(e.data.coins_min, e.data.coins_max):
		_drop(coin, pos)
	if not powerups.is_empty() and randf() < e.data.powerup_chance:
		_drop(powerups.pick_random(), pos)


func _on_enemy_exploded(e: Enemy, radius: float) -> void:
	effects.ring(e.global_position, radius, Color(1, 0.6, 0.2))
	effects.burst(e.global_position, Color(1, 0.7, 0.3), 30, 220.0, Vector2.ZERO, 0.0, 3.0)
	camera.shake(shake_on_explosion)
	Sfx.play("explode")


func _drop(item: PickupData, pos: Vector2) -> void:
	if not item or not pickup_scene:
		return
	var p := pickup_scene.instantiate() as Pickup
	p.data = item
	p.target = player
	p.position = pos
	pickups.add_child.call_deferred(p)


func _on_impact(point: Vector2, normal: Vector2, color: Color, target: Object) -> void:
	if target == null:
		effects.burst(point, color, 4, 80.0, normal, 100.0, 1.5)


# --- Jogador ---

func _on_collected(item: PickupData) -> void:
	match item.kind:
		PickupData.Kind.COIN:
			Sfx.play("coin", 1.0, 0.08)
		PickupData.Kind.HEAL:
			Sfx.play("heal")
		_:
			Sfx.play("powerup")


func _on_player_hurt() -> void:
	hit_stop.stop(hit_stop_on_hurt, true)
	Sfx.play("hurt")
	camera.shake(shake_on_hurt)
	effects.burst(player.global_position, Color(1, 0.3, 0.3), 14, 140.0)


func _on_player_died() -> void:
	effects.burst(player.global_position, Color(1, 0.3, 0.3), 40, 200.0, Vector2.ZERO, 0.0, 3.0)
	Sfx.play("die")
	await get_tree().create_timer(0.8).timeout
	Sfx.play("game_over")
	hud.show_game_over(spawner.wave, player.coins)
