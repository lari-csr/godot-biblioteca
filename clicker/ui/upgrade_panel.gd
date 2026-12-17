class_name UpgradePanel
extends VBoxContainer
## Melhorias liberadas (marcos atingidos) e ainda não compradas.

signal bought(upgrade: UpgradeData, button: ShopButton)
signal failed(upgrade: UpgradeData, button: ShopButton)
## Uma melhoria nova apareceu na lista.
signal revealed(upgrade: UpgradeData)

@export var economy: Economy
@export var refresh_rate: float = 8.0

var _list: VBoxContainer
var _empty: Label
var _rows: Dictionary = {}  ## id -> ShopButton
var _t: float = 0.0
var _seen: Dictionary = {}


func _ready() -> void:
	add_theme_constant_override("separation", 6)
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(scroll)
	_list = VBoxContainer.new()
	_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_list.add_theme_constant_override("separation", 6)
	scroll.add_child(_list)
	_empty = Label.new()
	_empty.text = "Nenhuma melhoria por enquanto.\nElas aparecem ao atingir marcos\n(cliques, geradores, pontos)."
	_empty.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_empty.modulate = Color(1, 1, 1, 0.5)
	_list.add_child(_empty)
	economy.state_reset.connect(func() -> void: _seen.clear(); rebuild())
	rebuild()


func _process(delta: float) -> void:
	_t += delta
	if _t >= 1.0 / refresh_rate:
		_t = 0.0
		rebuild()


## Recria a lista só se mudou; senão só atualiza preços.
func rebuild() -> void:
	var avail := economy.available_upgrades()
	var ids: Array = avail.map(func(u: UpgradeData) -> StringName: return u.id)
	var changed := ids.size() != _rows.size()
	if not changed:
		for id in ids:
			if not _rows.has(id):
				changed = true
				break
	if changed:
		for id in _rows:
			(_rows[id] as Node).queue_free()
		_rows.clear()
		for u in avail:
			var row := ShopButton.new()
			row.icon_color = u.color
			row.icon_sides = _sides(u)
			row.row_height = 62.0
			row.pressed.connect(_on_pressed.bind(u, row))
			_list.add_child(row)
			_rows[u.id] = row
			if not _seen.has(u.id):
				_seen[u.id] = true
				revealed.emit(u)
	_empty.visible = avail.is_empty()
	for u in avail:
		var c := Big.of(u.cost)
		var ok := economy.points.gte(c)
		var missing := "" if ok else "faltam %s" % NumberFormat.big(c.sub(economy.points))
		(_rows[u.id] as ShopButton).set_data(u.display_name, u.describe(), NumberFormat.big(c), "", ok, missing)


func _sides(u: UpgradeData) -> int:
	match u.effect:
		UpgradeData.Effect.CLICK_MULT, UpgradeData.Effect.CLICK_FROM_PPS:
			return 3
		UpgradeData.Effect.ALL_MULT:
			return 0
	return u.generator.icon_sides if u.generator else 4


func _on_pressed(u: UpgradeData, row: ShopButton) -> void:
	if economy.buy_upgrade(u):
		bought.emit(u, row)
		rebuild()
	else:
		row.nudge()
		failed.emit(u, row)
