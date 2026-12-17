class_name ItemTooltip
## Monta a dica de um item. Se `equipped` vier, compara atributo por atributo.


static func text(s: ItemStack, equipped: ItemStack = null, extra: String = "") -> String:
	var it := s.item
	var t := "[font_size=17][color=#%s]%s[/color][/font_size]" % [UiKit.hex(it.rarity_color()), it.display_name]
	if s.count > 1:
		t += " ×%d" % s.count
	var kind := ItemData.TYPE_NAMES[it.type]
	if it.is_equipment():
		kind = "%s · %s" % [it.rarity_name(), ItemData.SLOT_NAMES[it.slot]]
	t += "\n[color=#%s][font_size=12]%s[/font_size][/color]" % [UiKit.hex(UiKit.TEXT_DIM), kind]
	if it.is_equipment():
		var keys: Array = s.stats.keys()
		if equipped and equipped != s:
			for k in equipped.stats:
				if not keys.has(k):
					keys.append(k)
		for k in keys:
			var v := float(s.stats.get(k, 0.0))
			var line := Stat.bonus_text(k, v)
			if equipped and equipped != s:
				var diff := v - float(equipped.stats.get(k, 0.0))
				if diff != 0.0:
					line += "  [color=#%s](%s%s)[/color]" % [UiKit.hex(UiKit.GOOD if diff > 0 else UiKit.BAD),
						"+" if diff > 0 else "−", Stat._num(absf(diff))]
			var r: Vector2 = it.stat_ranges.get(k, Vector2.ZERO)
			t += "\n" + line + ("  [color=#777][font_size=11](%d–%d)[/font_size][/color]" % [r.x, r.y] if r != Vector2.ZERO else "")
		t += "\n[color=#%s][font_size=12]Qualidade do sorteio: %d%%[/font_size][/color]" % [UiKit.hex(UiKit.TEXT_DIM), int(s.quality() * 100)]
		if equipped and equipped != s:
			t += "\n[color=#%s][font_size=12]Comparado com: %s[/font_size][/color]" % [UiKit.hex(UiKit.TEXT_DIM), equipped.item.display_name]
		elif equipped == s:
			t += "\n[color=#%s][font_size=12]Equipado[/font_size][/color]" % UiKit.hex(UiKit.GOOD)
	if it.heal_hp > 0:
		t += "\nRecupera %d de vida" % int(it.heal_hp)
	if it.heal_mp > 0:
		t += "\nRecupera %d de mana" % int(it.heal_mp)
	if it.apply_status:
		t += "\n%s: %s" % [it.apply_status.display_name, it.apply_status.describe()]
	if it.description != "":
		t += "\n[i][color=#%s]%s[/color][/i]" % [UiKit.hex(UiKit.TEXT_DIM), it.description]
	if it.price > 0:
		t += "\n[color=#%s]Preço: %d[/color]" % [UiKit.hex(UiKit.GOLD), it.price]
	if extra != "":
		t += "\n[color=#%s][font_size=12]%s[/font_size][/color]" % [UiKit.hex(UiKit.TEXT_DIM), extra]
	return t


static func build(s: ItemStack, equipped: ItemStack = null, extra: String = "") -> Control:
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", UiKit.panel_style(Color(0.06, 0.07, 0.1, 0.97), s.item.rarity_color(), 6, 10))
	panel.add_child(UiKit.rich(text(s, equipped, extra), 270))
	return panel
