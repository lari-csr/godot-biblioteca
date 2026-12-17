class_name WavePreview
extends PanelContainer
## Mostra o que vem na próxima onda: ícone, quantidade e o que tem de especial.

var _title: Label
var _list: VBoxContainer


func _ready() -> void:
	add_theme_stylebox_override("panel", UiKit.panel_style(UiKit.BG, UiKit.BORDER, 8, 8))
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 2)
	add_child(box)
	_title = UiKit.label("", 15, UiKit.GOLD)
	box.add_child(_title)
	_list = VBoxContainer.new()
	_list.add_theme_constant_override("separation", 0)
	box.add_child(_list)


## index: número da onda (começa em 0). null = acabaram.
func show_wave(w: WaveData, index: int) -> void:
	for c in _list.get_children():
		c.queue_free()
	if w == null:
		_title.text = "Última onda!"
		return
	_title.text = "Próxima: onda %d" % (index + 1)
	for row: Array in w.summary():
		var d: EnemyData = row[0]
		var line := HBoxContainer.new()
		line.add_theme_constant_override("separation", 6)
		line.add_child(IconView.of_enemy(d, 26))
		var txt := VBoxContainer.new()
		txt.add_theme_constant_override("separation", -4)
		txt.add_child(UiKit.label("%d× %s" % [row[1], d.display_name], 14))
		var traits := d.traits_text()
		if traits != "":
			txt.add_child(UiKit.label(traits, 11, UiKit.TEXT_DIM))
		line.add_child(txt)
		_list.add_child(line)
	if w.hp_mult > 1.0:
		_list.add_child(UiKit.label("vida ×%.1f" % w.hp_mult, 12, UiKit.BAD))
