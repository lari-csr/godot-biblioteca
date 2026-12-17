class_name Hud
extends Control
## Tela do jogo: vida, mana, XP, moedas, status, relógio, reputação,
## missões ativas, barra de atalhos, mensagens e aviso de interação.

var player: Player
var clock: GameClock
var reputation: Reputation
var quest_log: QuestLog

var _bars: Control
var _top_right: RichTextLabel
var _log: VBoxContainer
var _prompt: Label
var _potion: Control
var _t: float = 0.0


func setup(p: Player, c: GameClock, r: Reputation, q: QuestLog) -> void:
	player = p
	clock = c
	reputation = r
	quest_log = q
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	# vida / mana / XP
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", UiKit.panel_style(Color(0.07, 0.08, 0.12, 0.8), Color(0.3, 0.33, 0.45), 8, 8))
	panel.position = Vector2(10, 10)
	add_child(panel)
	_bars = Control.new()
	_bars.custom_minimum_size = Vector2(290, 92)
	_bars.draw.connect(_draw_bars)
	panel.add_child(_bars)
	var icons := StatusIcons.new()
	icons.status = player.status
	icons.position = Vector2(12, 128)
	add_child(icons)
	# canto direito
	_top_right = UiKit.rich("", 330)
	_top_right.position = Vector2(940, 10)
	_top_right.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_top_right)
	# barra de atalhos + poção
	var bar := HBoxContainer.new()
	bar.add_theme_constant_override("separation", 6)
	bar.position = Vector2(493, 648)
	add_child(bar)
	for i in player.skill_bar.size:
		var v := SkillSlotView.new()
		v.bar = player.skill_bar
		v.index = i
		v.stats = player.stats
		bar.add_child(v)
	var pot := Control.new()
	pot.custom_minimum_size = Vector2(54, 54)
	pot.tooltip_text = "Q: usa uma poção de vida"
	pot.draw.connect(func() -> void: _draw_potion(pot))
	_potion = pot
	bar.add_child(pot)
	# mensagens
	_log = VBoxContainer.new()
	_log.position = Vector2(12, 470)
	_log.custom_minimum_size = Vector2(440, 170)
	_log.alignment = BoxContainer.ALIGNMENT_END
	_log.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_log)
	_prompt = UiKit.label("", 17, Color.WHITE)
	_prompt.add_theme_color_override("font_outline_color", Color.BLACK)
	_prompt.add_theme_constant_override("outline_size", 5)
	_prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_prompt.position = Vector2(0, 600)
	_prompt.size = Vector2(1280, 30)
	add_child(_prompt)
	var help := UiKit.label("WASD andar · Espaço atacar · E falar · 1-4 habilidades · Q poção\nI ficha · K habilidades · J diário · F5 salvar · F9 carregar\nDebug: F1 XP + moedas + itens · F2 +1 hora", 11, Color(1, 1, 1, 0.6))
	help.add_theme_color_override("font_outline_color", Color.BLACK)
	help.add_theme_constant_override("outline_size", 3)
	help.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	add_child(help)
	help.reset_size()
	help.position = Vector2(1270 - help.size.x, 712 - help.size.y)
	player.interactor.target_changed.connect(func(t: Interactable) -> void:
		_prompt.text = "[E] %s" % t.prompt if t else "")


func message(text: String, color: Color = Color.WHITE) -> void:
	var l := UiKit.label(text, 15, color)
	l.add_theme_color_override("font_outline_color", Color.BLACK)
	l.add_theme_constant_override("outline_size", 4)
	_log.add_child(l)
	while _log.get_child_count() > 7:
		_log.get_child(0).free()
	var tw := l.create_tween()
	tw.tween_interval(4.0)
	tw.tween_property(l, "modulate:a", 0.0, 1.0)
	tw.tween_callback(l.queue_free)


func _process(delta: float) -> void:
	_t += delta
	_bars.queue_redraw()
	_potion.queue_redraw()
	_prompt.visible = not get_tree().paused
	if _t < 0.2:
		return
	_t = 0.0
	var night := " (noite)" if clock.is_night() else ""
	var t := "[right][font_size=18]%s%s[/font_size]\nReputação: [color=#%s]%s (%d)[/color]" % [
		clock.time_text(), night, UiKit.hex(UiKit.GOOD if reputation.value >= 0 else UiKit.BAD), reputation.tier_name(), reputation.value]
	var active := quest_log.in_journal().filter(func(q: QuestData) -> bool:
		return quest_log.state(q) != QuestLog.State.DONE)
	if not active.is_empty():
		t += "\n\n[b]Missões[/b] [color=#888](J)[/color]"
	for q: QuestData in active:
		var ready := quest_log.state(q) == QuestLog.State.READY
		t += "\n[color=#%s]%s[/color]" % ["7fe0ff" if ready else "ffd966", q.title]
		if ready:
			t += "\n[font_size=12]Entregar a %s[/font_size]" % quest_log.npc_name(q.turn_in_npc())
		else:
			for i in q.objectives.size():
				var pr := quest_log.objective_progress(q, i)
				t += "\n[font_size=12]%s %d/%d[/font_size]" % [q.objectives[i].describe(), pr.x, pr.y]
	_top_right.text = t + "[/right]"


func _draw_bars() -> void:
	var s := player.stats
	var f := _bars.get_theme_default_font()
	_bars.draw_string(f, Vector2(0, 14), "Nível %d" % s.level, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, UiKit.GOLD)
	_bars.draw_string(f, Vector2(0, 14), "%d moedas" % player.wallet.gold, HORIZONTAL_ALIGNMENT_RIGHT, 290, 14, UiKit.GOLD)
	if s.points > 0 or player.skill_tree.points > 0:
		_bars.draw_string(f, Vector2(80, 14), "pontos! (I/K)", HORIZONTAL_ALIGNMENT_LEFT, -1, 12, UiKit.GOOD)
	_bar(Vector2(0, 22), 290, 18, s.hp / s.max_hp(), Color(0.85, 0.2, 0.25), "Vida %d/%d" % [int(s.hp), int(s.max_hp())])
	_bar(Vector2(0, 46), 290, 18, s.mp / maxf(s.max_mp(), 1.0), Color(0.25, 0.45, 0.95), "Mana %d/%d" % [int(s.mp), int(s.max_mp())])
	_bar(Vector2(0, 70), 290, 12, float(s.xp) / s.xp_needed(), UiKit.GOLD, "XP %d/%d" % [s.xp, s.xp_needed()])


func _bar(p: Vector2, w: float, h: float, ratio: float, col: Color, text: String) -> void:
	_bars.draw_rect(Rect2(p, Vector2(w, h)), Color(0, 0, 0, 0.6))
	_bars.draw_rect(Rect2(p, Vector2(w * clampf(ratio, 0, 1), h)), col)
	var f := _bars.get_theme_default_font()
	var fs := 12 if h > 14 else 10
	_bars.draw_string_outline(f, p + Vector2(0, h - 3), text, HORIZONTAL_ALIGNMENT_CENTER, w, fs, 3, Color.BLACK)
	_bars.draw_string(f, p + Vector2(0, h - 3), text, HORIZONTAL_ALIGNMENT_CENTER, w, fs, Color.WHITE)


func _draw_potion(c: Control) -> void:
	var r := Rect2(Vector2.ZERO, c.size)
	c.draw_rect(r, Color(0.1, 0.11, 0.17, 0.9))
	var n := 0
	var potion: ItemData = null
	for s in player.inventory.slots:
		if s and s.item.heal_hp > 0.0:
			n += s.count
			potion = s.item
	if potion:
		ItemIcon.draw(c, potion, r.grow(-10))
	var f := c.get_theme_default_font()
	c.draw_string(f, Vector2(4, 14), "Q", HORIZONTAL_ALIGNMENT_LEFT, -1, 13, UiKit.GOLD)
	c.draw_string(f, Vector2(0, c.size.y - 5), str(n), HORIZONTAL_ALIGNMENT_RIGHT, c.size.x - 5, 13, Color.WHITE)
	c.draw_rect(r, Color(0.4, 0.45, 0.6), false, 2.0)
