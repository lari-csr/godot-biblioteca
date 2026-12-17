class_name ItemUse
## Usa um consumível num personagem. Devolve false se não teve efeito.


static func use(item: ItemData, stats: CharacterStats, status: StatusEffects = null) -> bool:
	if item.type != ItemData.Type.CONSUMABLE:
		return false
	var did := false
	if item.heal_hp > 0.0 and stats.hp < stats.max_hp():
		stats.heal(item.heal_hp)
		did = true
	if item.heal_mp > 0.0 and stats.mp < stats.max_mp():
		stats.restore_mp(item.heal_mp)
		did = true
	if status:
		if item.cures_debuffs and not status.active.is_empty():
			status.clear_debuffs()
			did = true
		if item.apply_status:
			status.apply(item.apply_status)
			did = true
	return did
