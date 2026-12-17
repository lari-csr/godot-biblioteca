class_name BuffList
extends VBoxContainer
## Bônus temporários ativos, com o tempo restante.

@export var economy: Economy

var _bars: Array[ProgressBar] = []


func _ready() -> void:
	economy.buffs_changed.connect(_rebuild)
	_rebuild()


func _rebuild() -> void:
	for c in get_children():
		c.queue_free()
	_bars.clear()
	for b in economy.buffs:
		var bar := ProgressBar.new()
		bar.show_percentage = false
		bar.custom_minimum_size = Vector2(0, 22)
		var fill := StyleBoxFlat.new()
		fill.bg_color = Color(1.0, 0.75, 0.2, 0.7)
		fill.set_corner_radius_all(4)
		bar.add_theme_stylebox_override("fill", fill)
		var l := Label.new()
		l.set_anchors_preset(Control.PRESET_FULL_RECT)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		l.add_theme_font_size_override("font_size", 14)
		l.add_theme_color_override("font_outline_color", Color.BLACK)
		l.add_theme_constant_override("outline_size", 4)
		bar.add_child(l)
		add_child(bar)
		_bars.append(bar)
	_process(0.0)


func _process(_delta: float) -> void:
	for i in mini(_bars.size(), economy.buffs.size()):
		var b: Dictionary = economy.buffs[i]
		_bars[i].max_value = float(b.duration)
		_bars[i].value = float(b.time)
		var parts: Array[String] = []
		if float(b.prod) != 1.0:
			parts.append("produção ×%s" % NumberFormat.small(float(b.prod), 1))
		if float(b.click) != 1.0:
			parts.append("clique ×%s" % NumberFormat.small(float(b.click), 1))
		(_bars[i].get_child(0) as Label).text = "%s: %s  (%ds)" % [b.title, ", ".join(parts), ceili(float(b.time))]
