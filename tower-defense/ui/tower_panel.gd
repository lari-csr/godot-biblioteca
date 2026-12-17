class_name TowerPanel
extends PanelContainer
## Painel da torre selecionada: nível, números, alvo, melhorar e vender.

signal upgrade_pressed
signal sell_pressed
signal target_pressed

var sell_ratio := 0.7
var tower: Tower
var _title: Label
var _stats: RichTextLabel
var _target: Button
var _upgrade: Button
var _sell: Button


func _ready() -> void:
	add_theme_stylebox_override("panel", UiKit.panel_style(UiKit.BG, UiKit.GOLD, 8, 8))
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 4)
	add_child(box)
	_title = UiKit.label("", 16, UiKit.GOLD)
	box.add_child(_title)
	_stats = RichTextLabel.new()
	_stats.bbcode_enabled = true
	_stats.fit_content = true
	_stats.scroll_active = false
	_stats.add_theme_font_size_override("normal_font_size", 13)
	_stats.add_theme_font_size_override("bold_font_size", 13)
	box.add_child(_stats)
	_target = UiKit.button("", func() -> void: target_pressed.emit(), 13)
	box.add_child(_target)
	_upgrade = UiKit.button("", func() -> void: upgrade_pressed.emit(), 13)
	box.add_child(_upgrade)
	_sell = UiKit.button("", func() -> void: sell_pressed.emit(), 13)
	box.add_child(_sell)
	hide()


func show_tower(t: Tower) -> void:
	tower = t
	visible = t != null
	refresh(-1)


## money: para desligar o botão de melhorar (-1 = não muda).
func refresh(money: int) -> void:
	if not tower or not is_instance_valid(tower):
		hide()
		return
	var d := tower.data
	_title.text = "%s  Nv %d/%d" % [d.display_name, tower.level, d.max_level()]
	var lines: Array[String] = []
	if tower.is_support():
		lines.append("Vizinhas: [b]+%d%%[/b] dano" % roundi(d.support_damage_at(tower.level) * 100))
		lines.append("            [b]+%d%%[/b] velocidade" % roundi(d.support_rate_at(tower.level) * 100))
		lines.append("Alcance: [b]%d[/b]" % roundi(tower.attack_range()))
	else:
		var dmg := "Dano/s" if d.kind == TowerData.Kind.LASER else "Dano"
		lines.append("%s: [b]%.0f[/b] (%s)" % [dmg, tower.damage(), EnemyData.TYPE_NAMES[d.damage_type]])
		if d.kind != TowerData.Kind.LASER:
			lines.append("Tiros/s: [b]%.1f[/b]" % tower.rate())
		lines.append("Alcance: [b]%d[/b]" % roundi(tower.attack_range()))
		if d.splash_radius > 0.0:
			lines.append("Área: [b]%d[/b]" % roundi(d.splash_radius))
		if d.slow_amount > 0.0:
			lines.append("Lentidão: [b]%d%%[/b] por %.1fs" % [roundi(d.slow_amount * 100), d.slow_time])
		if d.burn_dps > 0.0:
			lines.append("Queima: [b]%.0f/s[/b] por %.1fs" % [d.burn_dps, d.burn_time])
		if not d.hits_air:
			lines.append("[color=#%s]Não acerta voadores[/color]" % UiKit.hex(UiKit.BAD))
		if tower.buff_damage > 0.0:
			lines.append("[color=#%s]Suporte: +%d%% dano[/color]" % [UiKit.hex(UiKit.GOLD), roundi(tower.buff_damage * 100)])
		lines.append("Abates: [b]%d[/b]  Dano total: [b]%d[/b]" % [tower.kills, roundi(tower.total_damage)])
	_stats.text = "\n".join(lines)
	_target.visible = not tower.is_support()
	_target.text = "Alvo: %s (T)" % Tower.TARGETING_NAMES[tower.targeting]
	if tower.can_upgrade():
		var cost := d.upgrade_cost(tower.level)
		_upgrade.text = "Melhorar $%d (U)" % cost
		if money >= 0:
			_upgrade.disabled = cost > money
	else:
		_upgrade.text = "Nível máximo"
		_upgrade.disabled = true
	_sell.text = "Vender +$%d (X)" % tower.sell_value(sell_ratio)
