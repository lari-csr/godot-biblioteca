extends Node2D
## Demo: menu para escolher a fase e o jogo montado em volta de uma LevelMap.
## Liga os sistemas por sinais. Sons, mensagens e efeitos ficam aqui.

const MAP_ORIGIN := Vector2(16, 64)
const HELP := "Clique: construir / selecionar · Shift+clique: várias · Botão direito ou Esc: cancelar · " \
	+ "1-5 torres · U melhorar · X vender · T alvo · N onda · Espaço pausa · F velocidade · Debug: F1 +$, F2 pula onda"

## Fase escolhida (-1 = menu). Fica guardada ao recarregar a cena.
static var level_index := -1

@export var levels: Array[PackedScene] = []
@export var towers: Array[TowerData] = []
@export var debug_money: int = 500
## Fração das vidas para 3 e 2 estrelas.
@export var three_stars: float = 0.8
@export var two_stars: float = 0.4

var level: LevelMap
var grid: BuildGrid
var router: MazeRouter
var wallet: Wallet
var spawner: WaveSpawner
var builder: Builder
var cam: Camera2D
var shake: ScreenShake
var enemies: Node2D
var projectiles: Node2D
var fx: Node2D
var goal_cell: Vector2i

var hud: Hud
var preview: WavePreview
var build_menu: BuildMenu
var tower_panel: TowerPanel
var end_screen: EndScreen
var _toast: Label
var _paused_label: Label

var speed := 1
var paused := false
var game_over := false
var alive := 0
var _panel_timer := 0.0


func _ready() -> void:
	Engine.time_scale = 1.0
	if level_index < 0 or level_index >= levels.size():
		_build_menu()
	else:
		_start(level_index)


# --- montar a fase ---

func _start(i: int) -> void:
	level = levels[i].instantiate()
	level.position = MAP_ORIGIN
	add_child(level)
	cam = Camera2D.new()
	cam.anchor_mode = Camera2D.ANCHOR_MODE_FIXED_TOP_LEFT
	add_child(cam)
	cam.make_current()
	shake = ScreenShake.new()
	shake.camera = cam
	add_child(shake)

	grid = BuildGrid.new()
	grid.ground = level.ground
	add_child(grid)
	wallet = Wallet.new()
	wallet.money = level.start_money
	add_child(wallet)
	goal_cell = grid.cell_at(level.base.position)
	if level.maze_mode:
		router = MazeRouter.new()
		router.grid = grid
		add_child(router)
		router.routes_changed.connect(_reroute)

	var towers_node := Node2D.new()
	towers_node.name = "Towers"
	level.add_child(towers_node)
	enemies = Node2D.new()
	enemies.name = "Enemies"
	level.add_child(enemies)
	projectiles = Node2D.new()
	projectiles.name = "Projectiles"
	level.add_child(projectiles)
	fx = Node2D.new()
	fx.name = "Fx"
	level.add_child(fx)

	builder = Builder.new()
	builder.grid = grid
	builder.wallet = wallet
	builder.towers_parent = towers_node
	builder.projectile_parent = projectiles
	builder.router = router
	builder.route_goal = goal_cell
	var starts: Array[Vector2i] = []
	for s in level.spawns():
		starts.append(grid.cell_at(s.position))
	builder.route_starts = starts
	level.add_child(builder)

	spawner = WaveSpawner.new()
	spawner.waves = level.waves
	spawner.time_between = level.time_between_waves
	add_child(spawner)

	_build_ui()
	_connect()
	hud.set_title(level.title)
	hud.set_lives(level.base.lives, level.base.max_lives)
	hud.set_money(wallet.money)
	hud.set_wave(0, spawner.total())
	hud.set_speed(1)
	build_menu.update_money(wallet.money)
	preview.show_wave(spawner.next_wave(), 0)
	_message("Construa torres e aperte N (ou o botão) para começar.", UiKit.GOLD)


func _build_ui() -> void:
	var ui := CanvasLayer.new()
	ui.layer = 10
	add_child(ui)
	hud = Hud.new()
	ui.add_child(hud)
	var side := VBoxContainer.new()
	side.position = Vector2(1084, 64)
	side.size = Vector2(188, 624)
	side.add_theme_constant_override("separation", 8)
	ui.add_child(side)
	preview = WavePreview.new()
	side.add_child(preview)
	build_menu = BuildMenu.new()
	build_menu.setup(towers)
	side.add_child(build_menu)
	tower_panel = TowerPanel.new()
	tower_panel.sell_ratio = builder.sell_ratio
	side.add_child(tower_panel)
	var help := UiKit.label(HELP, 12, UiKit.TEXT_DIM)
	help.position = Vector2(16, 694)
	ui.add_child(help)
	_toast = UiKit.label("", 18)
	_toast.add_theme_color_override("font_outline_color", Color(0, 0, 0))
	_toast.add_theme_constant_override("outline_size", 6)
	_toast.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_toast.position = Vector2(16, 650)
	_toast.size = Vector2(1056, 30)
	_toast.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.add_child(_toast)
	_paused_label = UiKit.label("❚❚ PAUSADO — dá para construir", 22, UiKit.GOLD)
	_paused_label.add_theme_color_override("font_outline_color", Color(0, 0, 0))
	_paused_label.add_theme_constant_override("outline_size", 6)
	_paused_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_paused_label.position = Vector2(16, 76)
	_paused_label.size = Vector2(1056, 30)
	_paused_label.hide()
	ui.add_child(_paused_label)
	end_screen = EndScreen.new()
	ui.add_child(end_screen)


func _connect() -> void:
	wallet.changed.connect(func(m: int) -> void:
		hud.set_money(m)
		build_menu.update_money(m)
		tower_panel.refresh(m))
	level.base.damaged.connect(func(_a: int, lives: int) -> void:
		hud.set_lives(lives, level.base.max_lives)
		shake.shake(0.6)
		Sfx.play("base_hit"))
	level.base.destroyed.connect(_end.bind(false))
	spawner.spawn_requested.connect(func(d: EnemyData, path: int, hp_mult: float) -> void: _spawn(d, path, hp_mult))
	spawner.wave_started.connect(func(i: int) -> void:
		hud.set_wave(i + 1, spawner.total())
		preview.show_wave(spawner.next_wave(), i + 1)
		_message("Onda %d!" % (i + 1), UiKit.GOLD)
		Sfx.play("wave"))
	spawner.wave_spawned.connect(func(i: int) -> void:
		var bonus := spawner.waves[i].clear_bonus
		if bonus > 0:
			wallet.add(bonus)
			_message("Fim da onda %d: +$%d" % [i + 1, bonus], UiKit.GOLD))
	spawner.called_early.connect(func(bonus: int) -> void:
		wallet.add(bonus)
		_message("Chamou cedo: +$%d" % bonus, UiKit.GOLD)
		Sfx.play("coin"))
	spawner.all_spawned.connect(_check_win)
	hud.next_wave_pressed.connect(_call_wave)
	hud.speed_pressed.connect(_set_speed)
	build_menu.chosen.connect(_choose_tower)
	tower_panel.upgrade_pressed.connect(func() -> void: builder.upgrade_selected())
	tower_panel.sell_pressed.connect(func() -> void: builder.sell_selected())
	tower_panel.target_pressed.connect(func() -> void: _cycle_target())
	builder.placed.connect(func(t: Tower) -> void:
		t.fired.connect(_on_tower_fired)
		t.projectile_spawned.connect(func(p: Projectile) -> void: p.impact.connect(_on_impact))
		Explosion.spawn(fx, t.position, 30.0, Color(0.8, 0.9, 1.0))
		Sfx.play("build"))
	builder.upgraded.connect(func(t: Tower) -> void:
		Explosion.spawn(fx, t.position, 40.0, UiKit.GOLD)
		DamageNumber.spawn(fx, t.position, "Nível %d!" % t.level, UiKit.GOLD, 16)
		Sfx.play("upgrade"))
	builder.sold.connect(func(t: Tower, refund: int) -> void:
		DamageNumber.spawn(fx, t.position, "+$%d" % refund, UiKit.GOLD, 16)
		Sfx.play("sell"))
	builder.failed.connect(func(r: String) -> void:
		_message(r, UiKit.BAD)
		Sfx.play("error"))
	builder.selection_changed.connect(func(t: Tower) -> void:
		tower_panel.show_tower(t)
		tower_panel.refresh(wallet.money)
		build_menu.visible = t == null)
	builder.placing_changed.connect(func(d: TowerData) -> void: build_menu.set_active(d))
	end_screen.restart_pressed.connect(func() -> void: _go(level_index))
	end_screen.next_pressed.connect(func() -> void: _go(level_index + 1))
	end_screen.menu_pressed.connect(func() -> void: _go(-1))


# --- inimigos ---

func _spawn(d: EnemyData, path: int, hp_mult: float) -> Enemy:
	var e := _make_enemy(d, hp_mult)
	e.set_meta("path", path)
	e.set_route(_route_for(d, path))
	return e


func _make_enemy(d: EnemyData, hp_mult: float, delay: float = 0.0) -> Enemy:
	var e := Enemy.new()
	e.setup(d, hp_mult, delay)
	e.set_meta("hp_mult", hp_mult)
	enemies.add_child(e)
	e.died.connect(_on_enemy_died)
	e.reached_end.connect(_on_enemy_reached)
	e.damaged.connect(func(en: Enemy, amount: float, type: EnemyData.DamageType) -> void:
		if amount >= 0.5:
			DamageNumber.spawn(fx, en.position, str(roundi(amount)), EnemyData.TYPE_COLORS[type], 13))
	alive += 1
	return e


## Caminho fixo, rota do labirinto ou linha reta (voadores).
func _route_for(d: EnemyData, path: int) -> PackedVector2Array:
	var start := level.entry_position(path)
	if d.flying:
		return PackedVector2Array([start, level.base.position])
	if level.maze_mode:
		return router.route(grid.cell_at(start), goal_cell)
	return level.path_points(path)


## Labirinto: a grade mudou, todo mundo recalcula a partir de onde vai.
func _reroute() -> void:
	if not enemies:
		return
	for n in enemies.get_children():
		var e := n as Enemy
		if e and e.is_alive() and not e.data.flying and not e.points.is_empty():
			var r := router.route(grid.cell_at(e.next_point()), goal_cell)
			if not r.is_empty():
				e.set_route(r, false)


func _on_enemy_died(e: Enemy) -> void:
	alive -= 1
	wallet.add(e.data.reward)
	DamageNumber.spawn(fx, e.position + Vector2(0, -14), "+$%d" % e.data.reward, UiKit.GOLD, 14)
	Explosion.spawn(fx, e.position, e.data.size * 1.6, e.data.color)
	Sfx.play("death", randf_range(0.9, 1.15))
	var d := e.data
	if d.split_into and d.split_count > 0:
		for k in d.split_count:
			var child := _make_enemy(d.split_into, float(e.get_meta("hp_mult", 1.0)), k * 0.25)
			child.copy_route(e)
	_check_win.call_deferred()


func _on_enemy_reached(e: Enemy) -> void:
	alive -= 1
	level.base.take(e.data.lives_cost)
	_check_win.call_deferred()


func _check_win() -> void:
	if not game_over and spawner.finished() and alive <= 0 and level.base.lives > 0:
		_end(true)


func _end(won: bool) -> void:
	if game_over:
		return
	game_over = true
	builder.cancel()
	builder.select(null)
	builder.set_process_unhandled_input(false)
	Engine.time_scale = 0.0
	Sfx.play("win" if won else "lose")
	end_screen.show_result(won, level.base.stars(three_stars, two_stars) if won else 0,
		level.base.lives, level.base.max_lives, level_index + 1 < levels.size())


func _go(i: int) -> void:
	level_index = i
	Engine.time_scale = 1.0
	get_tree().reload_current_scene()


# --- efeitos ---

func _on_tower_fired(t: Tower) -> void:
	match t.data.kind:
		TowerData.Kind.CANNON:
			Sfx.play("cannon", randf_range(0.9, 1.1))
		TowerData.Kind.FROST:
			Sfx.play("ice", randf_range(0.9, 1.1))
		_:
			Sfx.play("shoot", randf_range(0.85, 1.2))


func _on_impact(at: Vector2, radius: float, color: Color) -> void:
	if radius > 0.0:
		Explosion.spawn(fx, at, radius, color)
		Sfx.play("boom", randf_range(0.85, 1.15))
		shake.shake(0.12)
	else:
		Explosion.spawn(fx, at, 8.0, color)


# --- controles ---

func _choose_tower(d: TowerData) -> void:
	if game_over:
		return
	if not wallet.can_pay(d.cost):
		_message("Dinheiro insuficiente", UiKit.BAD)
		Sfx.play("error")
		return
	builder.start_placing(d)
	Sfx.play("click")


func _call_wave() -> void:
	if game_over or not spawner.can_call():
		return
	spawner.call_next()


func _cycle_target() -> void:
	builder.cycle_target_selected()
	Sfx.play("click")


## 0 = liga/desliga a pausa. 1-3 = velocidade.
func _set_speed(s: int) -> void:
	if game_over:
		return
	if s == 0:
		paused = not paused
	else:
		speed = s
		paused = false
	Engine.time_scale = 0.0 if paused else float(speed)
	hud.set_speed(0 if paused else speed)
	_paused_label.visible = paused
	Sfx.play("click")


func _unhandled_input(event: InputEvent) -> void:
	if not level or not event.is_pressed() or event.is_echo():
		return
	for i in towers.size():
		if event.is_action_pressed("build_%d" % (i + 1)):
			_choose_tower(towers[i])
			return
	if event.is_action_pressed("upgrade"):
		builder.upgrade_selected()
	elif event.is_action_pressed("sell"):
		builder.sell_selected()
	elif event.is_action_pressed("cycle_target"):
		_cycle_target()
	elif event.is_action_pressed("next_wave"):
		_call_wave()
	elif event.is_action_pressed("pause"):
		_set_speed(0)
	elif event.is_action_pressed("speed"):
		_set_speed(speed % 3 + 1)
	elif event.is_action_pressed("cancel"):
		builder.cancel()
	elif event.is_action_pressed("debug_money"):
		wallet.add(debug_money)
		_message("Debug: +$%d" % debug_money, Color(1, 0.5, 0.5))
	elif event.is_action_pressed("debug_skip"):
		if not game_over:
			spawner.skip()
			_message("Debug: pulou a onda", Color(1, 0.5, 0.5))
	else:
		return
	get_viewport().set_input_as_handled()


func _process(_delta: float) -> void:
	if not level:
		return
	hud.set_next(spawner.can_call() and not game_over, spawner.current < 0, spawner.countdown, spawner.early_bonus())
	# painel da torre (abates mudam) a cada 0,25 s de tempo real
	var now := Time.get_ticks_msec() / 1000.0
	if tower_panel.visible and now >= _panel_timer:
		_panel_timer = now + 0.25
		tower_panel.refresh(wallet.money)


func _message(t: String, c: Color = Color.WHITE) -> void:
	_toast.text = t
	_toast.add_theme_color_override("font_color", c)
	_toast.modulate.a = 1.0
	var tw := _toast.create_tween()
	tw.set_ignore_time_scale(true)
	tw.tween_interval(1.6)
	tw.tween_property(_toast, "modulate:a", 0.0, 0.5)


# --- menu ---

func _build_menu() -> void:
	var ui := CanvasLayer.new()
	add_child(ui)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ui.add_child(center)
	var p := UiKit.panel(30)
	center.add_child(p)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 14)
	p.add_child(box)
	var title := UiKit.label("Tower Defense", 42, UiKit.GOLD)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(title)
	box.add_child(UiKit.label("Escolha a fase de teste:", 17, UiKit.TEXT_DIM))
	for i in levels.size():
		var info: LevelMap = levels[i].instantiate()
		var desc := "Labirinto: suas torres viram paredes" if info.maze_mode else "Caminho fixo, com duas entradas"
		var b := UiKit.button("Fase %d — %s\n%s · %d ondas" % [i + 1, info.title, desc, info.waves.size()],
			func() -> void: _go(i), 18)
		b.custom_minimum_size = Vector2(520, 70)
		box.add_child(b)
		info.free()
	var keys := UiKit.label("Controles\n" + HELP.replace(" · ", "\n"), 14, UiKit.TEXT_DIM)
	box.add_child(keys)
