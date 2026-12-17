class_name GeneratorPanel
extends VBoxContainer
## Lista de geradores com seletor de quantidade (×1, ×10, Máx).
## Mostra só os revelados e um "???" para o próximo.

signal bought(gen: GeneratorData, amount: int, cost: Big, button: ShopButton)
signal failed(gen: GeneratorData, button: ShopButton)
signal amount_changed(mode: int)

enum Amount { ONE, TEN, MAX }

@export var economy: Economy
## Atualizações por segundo dos textos.
@export var refresh_rate: float = 10.0

var amount_mode: Amount = Amount.ONE
var _rows: Array[ShopButton] = []
var _mode_buttons: Array[Button] = []
var _t: float = 0.0


func _ready() -> void:
	add_theme_constant_override("separation", 6)
	var head := HBoxContainer.new()
	add_child(head)
	var title := Label.new()
	title.text = "Geradores"
	title.add_theme_font_size_override("font_size", 22)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(title)
	var group := ButtonGroup.new()
	for i in 3:
		var b := Button.new()
		b.text = ["×1", "×10", "Máx"][i]
		b.toggle_mode = true
		b.button_group = group
		b.focus_mode = Control.FOCUS_NONE
		b.custom_minimum_size = Vector2(56, 32)
		b.button_pressed = i == 0
		b.pressed.connect(set_amount.bind(i))
		head.add_child(b)
		_mode_buttons.append(b)
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(scroll)
	var list := VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list.add_theme_constant_override("separation", 6)
	scroll.add_child(list)
	for g in economy.config.generators:
		var row := ShopButton.new()
		row.icon_color = g.color
		row.icon_sides = g.icon_sides
		row.tooltip_text = g.description
		row.pressed.connect(_on_row_pressed.bind(g, row))
		list.add_child(row)
		_rows.append(row)
	refresh()


func set_amount(mode: int) -> void:
	amount_mode = mode as Amount
	_mode_buttons[mode].button_pressed = true
	amount_changed.emit(mode)
	refresh()


func cycle_amount() -> void:
	set_amount((int(amount_mode) + 1) % 3)


func _process(delta: float) -> void:
	_t += delta
	if _t >= 1.0 / refresh_rate:
		_t = 0.0
		refresh()


## Quantas unidades o botão compra agora.
func amount_for(g: GeneratorData) -> int:
	match amount_mode:
		Amount.TEN:
			return 10
		Amount.MAX:
			return maxi(economy.max_buy(g), 1)
	return 1


func refresh() -> void:
	var shown_locked := false
	for i in _rows.size():
		var g: GeneratorData = economy.config.generators[i]
		var row := _rows[i]
		if not economy.is_revealed(g):
			row.visible = not shown_locked
			shown_locked = true
			row.locked = true
			row.set_data("???", "Ganhe %s nesta rodada para revelar" % NumberFormat.big(Big.of(g.base_cost * economy.config.reveal_fraction)),
				"", "", false)
			continue
		row.visible = true
		row.locked = false
		var n := amount_for(g)
		var cost := economy.cost_of(g, n)
		var ok := economy.points.gte(cost)
		var unit := NumberFormat.big(economy.generator_unit_pps(g), 1)
		var info := "+%s/s cada" % unit
		if economy.count(g) > 0:
			info += "  ·  total %s/s" % NumberFormat.big(economy.generator_pps(g), 1)
		var missing := "" if ok else "faltam %s" % NumberFormat.big(cost.sub(economy.points))
		row.set_data(g.display_name, info, "%s  (×%d)" % [NumberFormat.big(cost), n],
			str(economy.count(g)), ok, missing)


func _on_row_pressed(g: GeneratorData, row: ShopButton) -> void:
	if row.locked:
		return
	var n := amount_for(g)
	if amount_mode == Amount.MAX and economy.max_buy(g) == 0:
		n = 0
	var cost := economy.cost_of(g, n)
	if n > 0 and economy.buy(g, n):
		bought.emit(g, n, cost, row)
	else:
		row.nudge()
		failed.emit(g, row)
	refresh()
