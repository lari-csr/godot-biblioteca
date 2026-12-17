extends Control
## Escolha de fase do puzzle aberto (Router.puzzle). As fases são
## liberadas aos poucos (Progress) e mostram as estrelas ganhas.


func _ready() -> void:
	theme = UI.theme()
	set_anchors_preset(Control.PRESET_FULL_RECT)
	var info := Router.puzzle
	if not info:
		Router.open_menu.call_deferred()
		return
	var bg := ColorRect.new()
	bg.color = UI.BG
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	var title := UI.label(self, info.title, 20, info.color.lerp(Color.WHITE, 0.4))
	title.position = Vector2(0, 14)
	title.size = Vector2(640, 26)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var desc := UI.label(self, info.description, 9, UI.DIM)
	desc.position = Vector2(60, 42)
	desc.size = Vector2(520, 24)
	desc.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var grid := GridContainer.new()
	grid.columns = 4
	grid.position = Vector2(44, 80)
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 8)
	add_child(grid)
	var levels := info.get_levels()
	var focus: Button
	for i in levels.size():
		var open := Progress.is_unlocked(info.id, i)
		var stars := Progress.stars(info.id, i)
		var b := UI.button(grid, "%d\n%s\n\n" % [i + 1, levels[i].title if open else "bloqueada"],
			Router.play.bind(info, i))
		b.custom_minimum_size = Vector2(132, 64)
		b.disabled = not open
		b.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		if open:
			b.draw.connect(func() -> void: UI.draw_stars(b, Vector2(66, 52), stars, 5.0, 13.0))
			if not focus or stars == 0 and Progress.stars(info.id, focus.get_index()) > 0:
				focus = b
	var back := UI.button(self, "Voltar (Esc)", Router.open_menu)
	back.position = Vector2(270, 316)
	back.size = Vector2(100, 24)
	if focus:
		focus.grab_focus.call_deferred()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("back"):
		get_viewport().set_input_as_handled()
		Router.open_menu()
