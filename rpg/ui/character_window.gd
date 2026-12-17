class_name CharacterWindow
extends GameWindow
## Ficha do personagem + equipamento + mochila.
## Mostra de onde vem cada ponto de atributo e o bônus de cada equipamento.

signal item_activated(view: SlotView)

var stats: CharacterStats
var inventory: Inventory
var equipment: Equipment
var wallet: Wallet

var _equip_views: Array[SlotView] = []
var _grid: InventoryGrid
var _header: RichTextLabel
var _sheet: GridContainer
var _equip_info: RichTextLabel
var _gold: Label


func _init() -> void:
	super("Personagem", Vector2(980, 520))


func setup(p_stats: CharacterStats, p_inv: Inventory, p_equip: Equipment, p_wallet: Wallet) -> void:
	stats = p_stats
	inventory = p_inv
	equipment = p_equip
	wallet = p_wallet
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 24)
	body.add_child(row)
	# esquerda: ficha
	var left := VBoxContainer.new()
	left.custom_minimum_size.x = 470
	left.add_theme_constant_override("separation", 8)
	row.add_child(left)
	_header = UiKit.rich("", 470)
	left.add_child(_header)
	_sheet = GridContainer.new()
	_sheet.columns = 4
	_sheet.add_theme_constant_override("h_separation", 12)
	left.add_child(_sheet)
	left.add_child(UiKit.label("Equipamento", 17, UiKit.GOLD))
	var eq_row := HBoxContainer.new()
	eq_row.add_theme_constant_override("separation", 8)
	left.add_child(eq_row)
	for slot in Equipment.SLOTS:
		var v := SlotView.new()
		v.mode = SlotView.Mode.EQUIPMENT
		v.equipment = equipment
		v.slot = slot
		v.compare = equipment
		v.activated.connect(item_activated.emit)
		eq_row.add_child(v)
		_equip_views.append(v)
	_equip_info = UiKit.rich("", 470)
	left.add_child(_equip_info)
	# direita: mochila
	var right := VBoxContainer.new()
	right.add_theme_constant_override("separation", 8)
	row.add_child(right)
	right.add_child(UiKit.label("Mochila", 17, UiKit.GOLD))
	_grid = InventoryGrid.new()
	_grid.columns = 6
	_grid.compare = equipment
	right.add_child(_grid)
	_grid.set_inventory(inventory)
	_grid.activated.connect(item_activated.emit)
	_gold = UiKit.label("", 16, UiKit.GOLD)
	right.add_child(_gold)
	right.add_child(UiKit.label("Arrastar: mover · Shift+arrastar: metade · Ctrl+arrastar: 1\nClique direito: usar / equipar / desequipar", 12, UiKit.TEXT_DIM))
	stats.changed.connect(_maybe_refresh)
	stats.xp_changed.connect(func(_a: int, _b: int) -> void: _maybe_refresh())
	equipment.changed.connect(func(_s: int) -> void: _maybe_refresh())
	inventory.changed.connect(_maybe_refresh)
	wallet.changed.connect(func(_g: int) -> void: _maybe_refresh())


func _maybe_refresh() -> void:
	if visible:
		refresh()


func refresh() -> void:
	_header.text = "[font_size=18]Nível [b]%d[/b][/font_size]   XP %d / %d   ·   Vida %d/%d   ·   Mana %d/%d\n%s" % [
		stats.level, stats.xp, stats.xp_needed(), int(stats.hp), int(stats.max_hp()), int(stats.mp), int(stats.max_mp()),
		"[color=#%s]Pontos para distribuir: %d[/color]" % [UiKit.hex(UiKit.GOOD), stats.points] if stats.points > 0 else "[color=#888]Sem pontos (ganhe 3 por nível)[/color]"]
	for c in _sheet.get_children():
		c.queue_free()
	for h in ["Atributo", "Total", "De onde vem", ""]:
		_sheet.add_child(UiKit.label(h, 12, UiKit.TEXT_DIM))
	for s in Stat.ALL:
		_sheet.add_child(UiKit.label(Stat.label(s), 15))
		_sheet.add_child(UiKit.label(Stat._num(stats.get_stat(s)), 16, UiKit.GOLD))
		var parts: Array[String] = ["base %s" % Stat._num(stats.base_value(s))]
		if stats.allocated_value(s) != 0.0:
			parts.append("pontos +%s" % Stat._num(stats.allocated_value(s)))
		for src in [[&"equip", "equip."], [&"passives", "passivas"], [&"status", "status"]]:
			var v := stats.modifier_value(src[0], s)
			if v != 0.0:
				parts.append("%s %s%s" % [src[1], "+" if v > 0 else "", Stat._num(v)])
		_sheet.add_child(UiKit.label(" · ".join(parts), 12, UiKit.TEXT_DIM))
		var b := UiKit.button("+%s" % Stat._num(stats.curve.point_value(s)), stats.allocate.bind(s))
		b.disabled = stats.points <= 0
		b.custom_minimum_size = Vector2(44, 0)
		_sheet.add_child(b)
	var lines: Array[String] = []
	for slot in Equipment.SLOTS:
		var it := equipment.get_item(slot)
		if it == null:
			lines.append("[color=#666]%s: vazio[/color]" % ItemData.SLOT_NAMES[slot])
			continue
		var bonus: Array[String] = []
		for k in it.stats:
			bonus.append(Stat.bonus_text(k, it.stats[k]))
		lines.append("%s: [color=#%s]%s[/color]  %s" % [ItemData.SLOT_NAMES[slot], UiKit.hex(it.item.rarity_color()),
			it.item.display_name, ", ".join(bonus)])
	var dodge := int(stats.dodge_chance() * 100)
	lines.append("[color=#%s][font_size=12]Desvio %d%% · dano recebido −%s por golpe (defesa × %s)[/font_size][/color]" % [
		UiKit.hex(UiKit.TEXT_DIM), dodge, Stat._num(stats.get_stat(Stat.DEFESA) * stats.defense_factor), Stat._num(stats.defense_factor)])
	_equip_info.text = "\n".join(lines)
	for v in _equip_views:
		v.refresh()
	_grid.refresh()
	_gold.text = "Moedas: %d" % wallet.gold
