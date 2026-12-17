class_name StatsPanel
extends ScrollContainer
## Estatísticas: cliques, pontos ganhos, tempo jogado e mais.

@export var economy: Economy
@export var tracker: AchievementTracker

var _values: Dictionary = {}  ## chave -> Label
var _t: float = 0.0


func _ready() -> void:
	horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	var grid := GridContainer.new()
	grid.columns = 2
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("h_separation", 16)
	grid.add_theme_constant_override("v_separation", 6)
	add_child(grid)
	var rows := [
		["", "Agora"], ["points", "Pontos"], ["pps", "Por segundo"], ["click", "Por clique"],
		["", "Pontos ganhos"], ["run", "Nesta rodada"], ["life", "Desde sempre"], ["clicks_earned", "Com cliques"],
		["", "Cliques e tempo"], ["clicks", "Total de cliques"], ["run_clicks", "Cliques nesta rodada"],
		["time", "Tempo jogado"], ["run_time", "Tempo nesta rodada"],
		["", "Outros"], ["gens", "Geradores"], ["ups", "Melhorias compradas"], ["ach", "Conquistas"],
		["bonus", "Bônus clicados"], ["combo", "Maior combo"], ["prest", "Prestígios"],
	]
	for r: Array in rows:
		var k: String = r[0]
		var name_label := Label.new()
		name_label.text = r[1]
		var val := Label.new()
		if k == "":
			name_label.add_theme_font_size_override("font_size", 18)
			name_label.add_theme_color_override("font_color", Color(0.55, 0.85, 1.0))
		else:
			name_label.modulate = Color(1, 1, 1, 0.75)
			val.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			val.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
			_values[k] = val
		grid.add_child(name_label)
		grid.add_child(val)
	refresh()


func _process(delta: float) -> void:
	_t += delta
	if _t >= 0.25 and is_visible_in_tree():
		_t = 0.0
		refresh()


func refresh() -> void:
	var e := economy
	var ups := 0
	for u in e.config.upgrades:
		if e.bought.has(u.id):
			ups += 1
	var v := {
		"points": NumberFormat.big(e.points), "pps": NumberFormat.big(e.pps(), 1),
		"click": NumberFormat.big(e.click_value(), 1),
		"run": NumberFormat.big(e.run_earned), "life": NumberFormat.big(e.lifetime_earned),
		"clicks_earned": NumberFormat.big(e.click_earned),
		"clicks": str(e.total_clicks), "run_clicks": str(e.run_clicks),
		"time": NumberFormat.time(e.play_time), "run_time": NumberFormat.time(e.run_time),
		"gens": str(e.total_owned()), "ups": "%d de %d" % [ups, e.config.upgrades.size()],
		"ach": "%d de %d" % [tracker.unlocked_count(), tracker.achievements.size()] if tracker else "-",
		"bonus": str(e.bonuses_clicked), "combo": str(e.best_combo), "prest": str(e.prestiges),
	}
	for k in v:
		(_values[k] as Label).text = v[k]
