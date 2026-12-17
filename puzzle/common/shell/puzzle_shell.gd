extends Control
## Tela em volta de qualquer puzzle: HUD (fase, movimentos, tempo, meta de
## estrelas), botões e atalhos (desfazer, refazer, reiniciar, dica, voltar),
## tela de vitória com estrelas e confete, e a tecla de debug F1 (pula a fase).
## Abre o puzzle e a fase guardados em Router.

const GAME_AREA := Rect2(10, 40, 620, 278)

var info: PuzzleInfo
var index: int = 0
var levels: Array[PuzzleLevel] = []
var game: PuzzleBase
var time: float = 0.0
var running: bool = false

var _title: Label
var _stats: Label
var _status: Label
var _message: Label
var _undo_btn: Button
var _redo_btn: Button
var _panel: Panel
var _panel_title: Label
var _panel_info: Label
var _stars_view: Control
var _stars_shown: int = 0
var _next_btn: Button
var _retry_btn: Button
var _levels_btn: Button
var _confetti: CPUParticles2D
var _message_tween: Tween


func _ready() -> void:
	theme = UI.theme()
	set_anchors_preset(Control.PRESET_FULL_RECT)
	info = Router.puzzle
	index = Router.level_index
	if not info:
		push_warning("Sem puzzle escolhido: voltando ao menu.")
		Router.open_menu.call_deferred()
		return
	levels = info.get_levels()
	_build_ui()
	game = info.scene.instantiate() as PuzzleBase
	$Game.add_child(game)
	game.moves_changed.connect(func(_m: int) -> void: _refresh_stats())
	game.solved.connect(_on_solved)
	game.failed.connect(_on_failed)
	game.sound_requested.connect(_on_sound)
	game.status_changed.connect(func(t: String) -> void: _status.text = t)
	_start_level()


func _build_ui() -> void:
	var bg := ColorRect.new()
	bg.color = UI.BG
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bg)
	var holder := Node2D.new()
	holder.name = "Game"
	add_child(holder)

	var top := ColorRect.new()
	top.color = Color(0, 0, 0, 0.35)
	top.position = Vector2.ZERO
	top.size = Vector2(640, 34)
	top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(top)
	_title = UI.label(self, "", 11, UI.ACCENT)
	_title.position = Vector2(8, 3)
	_stats = UI.label(self, "", 9, UI.TEXT)
	_stats.position = Vector2(8, 18)
	_status = UI.label(self, "", 10, UI.TEXT)
	_status.position = Vector2(330, 9)
	_status.size = Vector2(302, 16)
	_status.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT

	_message = UI.label(self, "", 10, Color(0.7, 1, 0.8))
	_message.position = Vector2(0, 302)
	_message.size = Vector2(640, 14)
	_message.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

	var bar := HBoxContainer.new()
	bar.position = Vector2(8, 324)
	bar.size = Vector2(624, 28)
	bar.add_theme_constant_override("separation", 6)
	bar.alignment = BoxContainer.ALIGNMENT_CENTER
	add_child(bar)
	for spec: Array in [["Fases (Esc)", _back], ["Desfazer (Ctrl+Z)", _undo], ["Refazer (Ctrl+Y)", _redo],
			["Reiniciar (R)", _restart], ["Dica (H)", _hint]]:
		var b := UI.button(bar, spec[0], spec[1])
		b.focus_mode = Control.FOCUS_NONE  # as setas ficam para o puzzle
		if spec[1] == _undo:
			_undo_btn = b
		elif spec[1] == _redo:
			_redo_btn = b

	_confetti = CPUParticles2D.new()
	_confetti.position = Vector2(320, -10)
	_confetti.emitting = false
	_confetti.one_shot = true
	_confetti.amount = 160
	_confetti.lifetime = 2.5
	_confetti.explosiveness = 0.85
	_confetti.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	_confetti.emission_rect_extents = Vector2(320, 4)
	_confetti.direction = Vector2(0, 1)
	_confetti.spread = 30.0
	_confetti.initial_velocity_min = 60.0
	_confetti.initial_velocity_max = 160.0
	_confetti.gravity = Vector2(0, 120)
	_confetti.angular_velocity_min = -360.0
	_confetti.angular_velocity_max = 360.0
	_confetti.scale_amount_min = 2.0
	_confetti.scale_amount_max = 4.0
	var ramp := Gradient.new()
	ramp.offsets = PackedFloat32Array([0.0, 0.25, 0.5, 0.75, 1.0])
	ramp.colors = PackedColorArray([Color(1, 0.4, 0.4), Color(1, 0.85, 0.3), Color(0.4, 1, 0.5), Color(0.4, 0.7, 1), Color(0.9, 0.5, 1)])
	_confetti.color_initial_ramp = ramp
	add_child(_confetti)

	_panel = Panel.new()
	_panel.position = Vector2(170, 90)
	_panel.size = Vector2(300, 170)
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.1, 0.1, 0.15, 0.96)
	sb.border_color = UI.ACCENT
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(6)
	_panel.add_theme_stylebox_override("panel", sb)
	_panel.visible = false
	add_child(_panel)
	_panel_title = UI.label(_panel, "", 16, UI.ACCENT)
	_panel_title.position = Vector2(0, 10)
	_panel_title.size = Vector2(300, 22)
	_panel_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_stars_view = Control.new()
	_stars_view.position = Vector2(150, 58)
	_stars_view.draw.connect(func() -> void: UI.draw_stars(_stars_view, Vector2.ZERO, _stars_shown, 13.0, 34.0))
	_panel.add_child(_stars_view)
	_panel_info = UI.label(_panel, "", 10, UI.TEXT)
	_panel_info.position = Vector2(0, 82)
	_panel_info.size = Vector2(300, 30)
	_panel_info.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var row := HBoxContainer.new()
	row.position = Vector2(20, 126)
	row.size = Vector2(260, 28)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 8)
	_panel.add_child(row)
	_next_btn = UI.button(row, "Próxima fase", _next_level)
	_retry_btn = UI.button(row, "Repetir", _restart)
	_levels_btn = UI.button(row, "Fases", _back)


func _start_level() -> void:
	_panel.visible = false
	var level := levels[index]
	_title.text = "%s — Fase %d: %s" % [info.title, index + 1, level.title]
	_status.text = ""
	_message.text = ""
	game.start(level, GAME_AREA)
	time = 0.0
	running = true
	_refresh_stats()


func _process(delta: float) -> void:
	if not game:
		return
	if running and not game.finished:
		time += delta
		_refresh_stats()
	_undo_btn.disabled = not game.supports_undo() or not game.history.can_undo()
	_redo_btn.disabled = not game.supports_undo() or not game.history.can_redo()


func _refresh_stats() -> void:
	var goal := game.goal_text()
	_stats.text = "Movimentos: %d    Tempo: %s    %s" % [game.moves, _fmt_time(time), goal]


func _fmt_time(t: float) -> String:
	return "%d:%02d" % [int(t) / 60, int(t) % 60]


func _unhandled_input(event: InputEvent) -> void:
	if not game:
		return
	if event.is_action_pressed("back"):
		get_viewport().set_input_as_handled()
		_back()
	elif _panel.visible:
		return
	elif event.is_action_pressed("undo"):
		get_viewport().set_input_as_handled()
		_undo()
	elif event.is_action_pressed("redo"):
		get_viewport().set_input_as_handled()
		_redo()
	elif event.is_action_pressed("restart"):
		get_viewport().set_input_as_handled()
		_restart()
	elif event.is_action_pressed("hint"):
		get_viewport().set_input_as_handled()
		_hint()
	elif event.is_action_pressed("debug_skip"):
		get_viewport().set_input_as_handled()
		_debug_skip()


# --- Ações ---

func _back() -> void:
	Router.open_levels(info)


func _undo() -> void:
	if game.undo():
		Sfx.play("move", 0.8)
	else:
		Sfx.play("wrong")


func _redo() -> void:
	if game.redo():
		Sfx.play("move", 1.2)
	else:
		Sfx.play("wrong")


func _restart() -> void:
	_panel.visible = false
	game.restart()
	time = 0.0
	running = true
	_status.text = ""
	_refresh_stats()


func _hint() -> void:
	if game.finished:
		return
	game.show_hint()
	if game.level.hint_text != "":
		show_message("Dica: " + game.level.hint_text, 4.0)


func _next_level() -> void:
	if index + 1 < levels.size():
		index += 1
		Router.level_index = index
		_start_level()
	else:
		_back()


## Debug: libera e abre a próxima fase sem jogar.
func _debug_skip() -> void:
	Progress.unlock(info.id, index + 1)
	show_message("[debug] fase pulada", 1.5)
	_next_level()


func show_message(text: String, time_s: float = 2.0) -> void:
	_message.text = text
	_message.modulate.a = 1.0
	if _message_tween:
		_message_tween.kill()
	_message_tween = create_tween()
	_message_tween.tween_interval(time_s)
	_message_tween.tween_property(_message, "modulate:a", 0.0, 0.4)


func _on_sound(id: StringName, value: float) -> void:
	if id == &"tone":
		Sfx.tone(value)
	else:
		Sfx.play(id, value if value > 0.0 else 1.0)


# --- Fim da fase ---

func _on_solved() -> void:
	running = false
	var stars := game.score_stars(time)
	Progress.complete(info.id, index, stars, game.moves, time)
	Sfx.play("win")
	_confetti.restart()
	_confetti.emitting = true
	_show_panel("Fase completa!", "Movimentos: %d    Tempo: %s" % [game.moves, _fmt_time(time)], true)
	_next_btn.visible = index + 1 < levels.size()
	_stars_shown = 0
	_stars_view.queue_redraw()
	for i in stars:
		await get_tree().create_timer(0.25).timeout
		_stars_shown = i + 1
		_stars_view.queue_redraw()
		Sfx.play("star", 1.0 + i * 0.15)
		TweenFx.pop(_stars_view, 1.2)


func _on_failed(reason: String) -> void:
	running = false
	Sfx.play("wrong")
	_show_panel("Não foi dessa vez", reason, false)
	_stars_shown = 0
	_stars_view.queue_redraw()


func _show_panel(title: String, text: String, won: bool) -> void:
	_panel_title.text = title
	_panel_info.text = text
	_next_btn.visible = won
	_panel.visible = true
	_panel.scale = Vector2(0.8, 0.8)
	_panel.pivot_offset = _panel.size / 2.0
	create_tween().tween_property(_panel, "scale", Vector2.ONE, 0.2).set_trans(Tween.TRANS_BACK)
	(_next_btn if won and index + 1 < levels.size() else _retry_btn).grab_focus.call_deferred()
