extends Control
## Cena do jogo: monta a interface e liga os componentes por sinais.
## A lógica fica nos componentes (Economy, SaveSystem, ComboCounter...).

@export var economy: Economy
@export var save_system: SaveSystem
@export var tracker: AchievementTracker
@export var combo: ComboCounter
@export var shake: ScreenShake
@export var spawner: BonusSpawner
@export var floating: FloatingText
@export var particles: BurstParticles
@export var toast: Toast
@export var debug_keys: DebugKeys
@export var offline_popup: OfflinePopup
## Nó que treme (contém a interface).
@export var ui_root: Control

@export_group("Sensação")
@export var crystal_color: Color = Color(0.35, 0.8, 1.0)
## Variação aleatória do tom do clique (0,08 = ±8%).
@export var click_pitch_variation: float = 0.08
## Compra "cara" (treme): custa mais que X segundos de produção...
@export var expensive_seconds: float = 30.0
## ...e mais que Y cliques.
@export var expensive_clicks: float = 50.0
@export var shake_strength: float = 7.0

var target: ClickTarget
var generator_panel: GeneratorPanel
var upgrade_panel: UpgradePanel
var options_panel: OptionsPanel
var _points: Label
var _pps: Label
var _combo_label: Label
var _combo_bar: ProgressBar
var _debug_label: Label
var _debug_msg: Label
var _last_save: float = 0.0
var _sound_on: bool = true


func _ready() -> void:
	_build_ui()
	target.pressed_at.connect(_on_click)
	generator_panel.bought.connect(_on_generator_bought)
	generator_panel.failed.connect(func(_g: GeneratorData, _b: ShopButton) -> void: Sfx.play("error"))
	upgrade_panel.bought.connect(_on_upgrade_bought)
	upgrade_panel.failed.connect(func(_u: UpgradeData, _b: ShopButton) -> void: Sfx.play("error"))
	tracker.unlocked.connect(_on_achievement)
	spawner.spawned.connect(func(_i: BonusItem) -> void: Sfx.play("bonus_spawn"))
	spawner.collected.connect(_on_bonus)
	economy.prestiged.connect(_on_prestige)
	save_system.offline_returned.connect(_on_offline)
	save_system.saving.connect(_on_saving)
	save_system.loaded.connect(_on_loaded)
	save_system.saved.connect(func() -> void: _last_save = 0.0)
	debug_keys.message.connect(_on_debug_message)
	options_panel.notation_changed.connect(func(n: int) -> void:
		NumberFormat.notation = n as NumberFormat.Notation)
	options_panel.sound_toggled.connect(_set_sound)
	options_panel.save_requested.connect(func() -> void:
		save_system.save_game()
		toast.show_message("Opções", "Jogo salvo", Color(0.55, 0.85, 1.0)))
	options_panel.reset_requested.connect(_hard_reset)


func _process(delta: float) -> void:
	_last_save += delta
	_points.text = NumberFormat.big(economy.points)
	_pps.text = "%s %s por segundo  ·  %s por clique" % [
		NumberFormat.big(economy.pps(), 1), economy.config.currency_name,
		NumberFormat.big(economy.click_value(), 1)]
	_combo_label.visible = combo.count >= 2
	_combo_bar.visible = _combo_label.visible
	if _combo_label.visible:
		var bonus := combo.multiplier()
		_combo_label.text = "Combo %d%s" % [combo.count,
			"  ·  clique ×%s" % NumberFormat.small(bonus, 2) if bonus > 1.0 else "  (bônus a partir de %d)" % combo.min_clicks]
		_combo_bar.value = combo.progress()
	_debug_label.visible = debug_keys.speed() != 1.0
	_debug_label.text = "DEBUG: tempo ×%s" % NumberFormat.small(debug_keys.speed())
	options_panel.save_info.text = "Salvamento automático a cada %ds (último: há %ds)" % [
		int(save_system.interval), int(_last_save)]


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("click_main"):
		# posição levemente aleatória para os números não se empilharem
		var c := target.global_position + target.size / 2.0
		target.press(c + Vector2(randf_range(-60, 60), randf_range(-60, 30)))
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("buy_amount"):
		generator_panel.cycle_amount()
		get_viewport().set_input_as_handled()


# --- reações ---

func _on_click(pos: Vector2) -> void:
	var mult := combo.register()
	var v := economy.click(mult)
	economy.register_combo(combo.count)
	var big_combo := combo.multiplier() > 1.0
	floating.spawn(pos, "+" + NumberFormat.big(v, 1),
		Color(1.0, 0.85, 0.35) if big_combo else Color.WHITE, 1.0 + minf(combo.count, 40) * 0.01)
	particles.burst(pos, 6 + mini(combo.count, 20) / 2, crystal_color)
	var pitch := 1.0 + randf_range(-click_pitch_variation, click_pitch_variation) + minf(combo.count, 40) * 0.006
	Sfx.play("click", pitch)
	_pulse(_points)


func _on_generator_bought(g: GeneratorData, n: int, cost: Big, button: ShopButton) -> void:
	var pos := button.global_position + Vector2(button.size.x * 0.75, button.size.y / 2.0)
	floating.spawn(pos, "+%d %s" % [n, g.display_name], g.color.lightened(0.3), 0.8)
	particles.burst(pos, 14, g.color)
	_feel_purchase(cost)


func _on_upgrade_bought(u: UpgradeData, button: ShopButton) -> void:
	var pos := button.global_position + button.size / 2.0
	floating.spawn(pos, u.describe(), Color(1.0, 0.85, 0.35), 0.8)
	particles.burst(pos, 24, u.color)
	Sfx.play("upgrade")
	_feel_purchase(Big.of(u.cost), false)


## Som e tremor proporcionais ao preço.
func _feel_purchase(cost: Big, sound: bool = true) -> void:
	var threshold := Big.max_of(economy.pps().mul_f(expensive_seconds), economy.click_value().mul_f(expensive_clicks))
	var expensive := cost.gt(threshold)
	if sound:
		Sfx.play("buy_big" if expensive else "buy", randf_range(0.95, 1.05))
	if expensive:
		var ratio := clampf(cost.log10() - threshold.log10(), 0.0, 1.5)
		shake.shake(shake_strength * (1.0 + ratio))


func _on_achievement(a: AchievementData) -> void:
	toast.show_message("Conquista!  (+%s%% em tudo)" % NumberFormat.small(economy.config.achievement_bonus * 100.0, 1),
		"%s\n%s" % [a.display_name, a.description], a.color)
	Sfx.play("achievement")


func _on_bonus(kind: BonusKind, at: Vector2) -> void:
	economy.register_bonus()
	if kind.instant_seconds > 0.0:
		var gain := Big.max_of(Big.of(kind.instant_min), economy.pps().mul_f(kind.instant_seconds))
		economy.earn(gain)
		floating.spawn(at, "+" + NumberFormat.big(gain), kind.color, 1.4)
	else:
		economy.add_buff(kind.id, kind.title, kind.prod_mult, kind.click_mult, kind.duration)
	toast.show_message("Bônus!", kind.describe(), kind.color)
	particles.burst(at, 40, kind.color)
	shake.shake(shake_strength * 0.6)
	Sfx.play("bonus_get")


func _on_prestige(gain: Big) -> void:
	toast.show_message("Recomeço!", "+%s %s" % [NumberFormat.big(gain), economy.config.prestige_name], Color(0.79, 0.63, 1.0))
	shake.shake(shake_strength * 2.5)
	particles.burst(target.global_position + target.size / 2.0, 80, Color(0.79, 0.63, 1.0))
	Sfx.play("prestige")
	save_system.save_game()


func _on_offline(seconds: float, gain: Big) -> void:
	offline_popup.show_gain(seconds, gain, economy.config.currency_name,
		economy.config.offline_max_hours, economy.config.offline_efficiency)
	Sfx.play("offline")


func _on_saving(data: Dictionary) -> void:
	data["notation"] = int(NumberFormat.notation)
	data["sound"] = _sound_on


func _on_loaded(data: Dictionary) -> void:
	NumberFormat.notation = int(data.get("notation", 0)) as NumberFormat.Notation
	_set_sound(bool(data.get("sound", true)))
	options_panel.set_values(int(NumberFormat.notation), _sound_on)


func _set_sound(on: bool) -> void:
	_sound_on = on
	Sfx.enabled = on


func _hard_reset() -> void:
	economy.hard_reset()
	save_system.delete_save()
	save_system.save_game()
	toast.show_message("Opções", "Progresso apagado", Color(1, 0.55, 0.5))


func _on_debug_message(text: String) -> void:
	_debug_msg.text = text
	_debug_msg.modulate.a = 1.0
	var tw := _debug_msg.create_tween()
	tw.tween_interval(1.2)
	tw.tween_property(_debug_msg, "modulate:a", 0.0, 0.5)


func _pulse(c: Control) -> void:
	c.pivot_offset = c.size / 2.0
	c.scale = Vector2(1.08, 1.08)
	c.create_tween().tween_property(c, "scale", Vector2.ONE, 0.15)


# --- montagem da interface ---

func _draw() -> void:
	var s := size
	var top := Color(0.07, 0.06, 0.13)
	var bottom := Color(0.03, 0.05, 0.1)
	for i in 24:
		var y := s.y * i / 24.0
		draw_rect(Rect2(0, y, s.x, s.y / 24.0 + 1), top.lerp(bottom, i / 23.0))
	# estrelinhas fixas
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	for i in 70:
		var p := Vector2(rng.randf() * s.x, rng.randf() * s.y)
		draw_circle(p, rng.randf_range(0.6, 1.6), Color(1, 1, 1, rng.randf_range(0.1, 0.35)))
	# brilho atrás do cristal
	draw_circle(Vector2(215, 330), 200, Color(crystal_color, 0.05))


func _build_ui() -> void:
	# coluna da esquerda
	var left := VBoxContainer.new()
	left.position = Vector2(20, 16)
	left.size = Vector2(390, 690)
	left.add_theme_constant_override("separation", 4)
	ui_root.add_child(left)
	_points = Label.new()
	_points.add_theme_font_size_override("font_size", 44)
	_points.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	left.add_child(_points)
	var cur := Label.new()
	cur.text = economy.config.currency_name
	cur.add_theme_font_size_override("font_size", 18)
	cur.add_theme_color_override("font_color", crystal_color)
	cur.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	left.add_child(cur)
	_pps = Label.new()
	_pps.add_theme_font_size_override("font_size", 15)
	_pps.modulate = Color(1, 1, 1, 0.75)
	_pps.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	left.add_child(_pps)
	var center := CenterContainer.new()
	center.size_flags_vertical = Control.SIZE_EXPAND_FILL
	left.add_child(center)
	target = ClickTarget.new()
	target.color = crystal_color
	center.add_child(target)
	_combo_label = Label.new()
	_combo_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_combo_label.add_theme_font_size_override("font_size", 18)
	_combo_label.add_theme_color_override("font_color", Color(1.0, 0.75, 0.3))
	left.add_child(_combo_label)
	_combo_bar = ProgressBar.new()
	_combo_bar.max_value = 1.0
	_combo_bar.show_percentage = false
	_combo_bar.custom_minimum_size = Vector2(0, 6)
	left.add_child(_combo_bar)
	var buffs := BuffList.new()
	buffs.economy = economy
	left.add_child(buffs)
	var help := Label.new()
	help.text = "Clique no cristal ou Espaço  ·  B: ×1 / ×10 / Máx\nClique na estrela dourada quando ela aparecer\nDebug: F1 tempo ×1/×10/×100 · F2 pontos · F3 1h fora · F4 bônus"
	help.add_theme_font_size_override("font_size", 12)
	help.modulate = Color(1, 1, 1, 0.55)
	help.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	left.add_child(help)

	# coluna do meio: abas
	var tabs := TabContainer.new()
	tabs.position = Vector2(425, 14)
	tabs.size = Vector2(420, 692)
	ui_root.add_child(tabs)
	upgrade_panel = UpgradePanel.new()
	upgrade_panel.name = "Melhorias"
	upgrade_panel.economy = economy
	tabs.add_child(upgrade_panel)
	var ach := AchievementPanel.new()
	ach.name = "Conquistas"
	ach.tracker = tracker
	tabs.add_child(ach)
	var stats := StatsPanel.new()
	stats.name = "Estatísticas"
	stats.economy = economy
	stats.tracker = tracker
	tabs.add_child(stats)
	var prest := PrestigePanel.new()
	prest.name = "Prestígio"
	prest.economy = economy
	tabs.add_child(prest)
	options_panel = OptionsPanel.new()
	options_panel.name = "Opções"
	tabs.add_child(options_panel)
	_style_tabs(tabs)

	# coluna da direita: geradores
	generator_panel = GeneratorPanel.new()
	generator_panel.economy = economy
	generator_panel.position = Vector2(860, 14)
	generator_panel.size = Vector2(404, 692)
	ui_root.add_child(generator_panel)

	# avisos de debug (fora do nó que treme)
	_debug_label = Label.new()
	_debug_label.position = Vector2(12, 2)
	_debug_label.add_theme_color_override("font_color", Color(1, 0.4, 0.4))
	add_child(_debug_label)
	_debug_msg = Label.new()
	_debug_msg.position = Vector2(440, 660)
	_debug_msg.size = Vector2(400, 30)
	_debug_msg.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_debug_msg.add_theme_font_size_override("font_size", 20)
	_debug_msg.add_theme_color_override("font_color", Color(1, 0.5, 0.5))
	_debug_msg.modulate.a = 0.0
	add_child(_debug_msg)


## Abas menores para as 5 caberem, e fundo no tom do jogo.
func _style_tabs(tabs: TabContainer) -> void:
	tabs.get_tab_bar().focus_mode = Control.FOCUS_NONE
	tabs.add_theme_font_size_override("font_size", 14)
	for st in ["tab_selected", "tab_unselected", "tab_hovered"]:
		var sb: StyleBox = tabs.get_theme_stylebox(st).duplicate()
		sb.content_margin_left = 7
		sb.content_margin_right = 7
		tabs.add_theme_stylebox_override(st, sb)
	var panel := StyleBoxFlat.new()
	panel.bg_color = Color(0.07, 0.08, 0.14, 0.9)
	panel.set_corner_radius_all(8)
	panel.corner_radius_top_left = 0
	panel.set_content_margin_all(10)
	tabs.add_theme_stylebox_override("panel", panel)
