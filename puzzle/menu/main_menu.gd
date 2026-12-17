extends Control
## Menu principal: um botão por minijogo, com as estrelas ganhas.

@export var puzzles: Array[PuzzleInfo] = []

var _desc: Label


func _ready() -> void:
	theme = UI.theme()
	set_anchors_preset(Control.PRESET_FULL_RECT)
	var bg := ColorRect.new()
	bg.color = UI.BG
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	var title := UI.label(self, "Puzzles", 24, UI.ACCENT)
	title.position = Vector2(0, 14)
	title.size = Vector2(640, 30)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var grid := GridContainer.new()
	grid.columns = 4
	grid.position = Vector2(40, 64)
	grid.size = Vector2(560, 200)
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 8)
	add_child(grid)
	var first: Button
	for p in puzzles:
		var count := p.get_levels().size()
		var b := UI.button(grid, "%s\n★ %d/%d" % [p.title, Progress.total_stars(p.id, count), count * 3],
			Router.open_levels.bind(p))
		b.custom_minimum_size = Vector2(134, 70)
		b.add_theme_font_size_override("font_size", 11)
		b.self_modulate = p.color.lerp(Color.WHITE, 0.55)
		b.focus_entered.connect(func() -> void: _desc.text = p.description)
		b.mouse_entered.connect(func() -> void: _desc.text = p.description)
		if not first:
			first = b
	_desc = UI.label(self, "", 10, UI.TEXT)
	_desc.position = Vector2(40, 232)
	_desc.size = Vector2(560, 40)
	_desc.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var row := HBoxContainer.new()
	row.position = Vector2(40, 282)
	row.size = Vector2(560, 26)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 10)
	add_child(row)
	UI.button(row, "Apagar progresso", func() -> void:
		Progress.reset_all()
		get_tree().reload_current_scene())
	var quit := UI.button(row, "Sair", func() -> void: get_tree().quit())
	quit.visible = not OS.has_feature("web")
	var help := UI.label(self, "Mouse, teclado (setas + Enter) ou controle (direcional + A).  No puzzle: Ctrl+Z desfaz, Ctrl+Y refaz, R reinicia, H dica, Esc volta, F1 pula a fase (debug).", 8, UI.DIM)
	help.position = Vector2(10, 330)
	help.size = Vector2(620, 24)
	help.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	help.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	if first:
		first.grab_focus.call_deferred()
