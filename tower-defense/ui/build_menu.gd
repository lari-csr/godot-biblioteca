class_name BuildMenu
extends PanelContainer
## Botões de construir: ícone, nome, preço e tecla. Avisa chosen(torre).

signal chosen(data: TowerData)

var towers: Array[TowerData] = []
var _buttons: Array[Button] = []


func setup(list: Array[TowerData]) -> void:
	towers = list
	add_theme_stylebox_override("panel", UiKit.panel_style(UiKit.BG, UiKit.BORDER, 8, 8))
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 4)
	add_child(box)
	box.add_child(UiKit.label("Construir", 15, UiKit.GOLD))
	for i in towers.size():
		var d := towers[i]
		var b := UiKit.button("", func() -> void: chosen.emit(d))
		b.custom_minimum_size = Vector2(0, 46)
		b.tooltip_text = d.description
		var row := HBoxContainer.new()
		row.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		row.offset_left = 4
		row.add_theme_constant_override("separation", 6)
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.add_child(row)
		row.add_child(IconView.of_tower(d, 38))
		var txt := VBoxContainer.new()
		txt.add_theme_constant_override("separation", -3)
		txt.alignment = BoxContainer.ALIGNMENT_CENTER
		txt.mouse_filter = Control.MOUSE_FILTER_IGNORE
		txt.add_child(UiKit.label("%d  %s" % [i + 1, d.display_name], 14))
		txt.add_child(UiKit.label("$%d" % d.cost, 13, UiKit.GOLD))
		row.add_child(txt)
		box.add_child(b)
		_buttons.append(b)


## Desliga o que não dá para pagar.
func update_money(money: int) -> void:
	for i in towers.size():
		_buttons[i].disabled = towers[i].cost > money
		_buttons[i].modulate.a = 0.55 if towers[i].cost > money else 1.0


## Destaca a torre que está sendo construída.
func set_active(d: TowerData) -> void:
	for i in towers.size():
		var on := towers[i] == d
		_buttons[i].add_theme_stylebox_override("normal", UiKit.panel_style(
			Color(0.3, 0.34, 0.5) if on else Color(0.18, 0.2, 0.28), UiKit.GOLD if on else UiKit.BORDER, 6, 6))
