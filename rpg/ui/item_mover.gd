class_name ItemMover
## Regras de arrastar entre espaços: inventário ↔ inventário (junta, divide, troca),
## inventário ↔ equipamento (só no espaço certo).


static func can_move(a: SlotView, b: SlotView) -> bool:
	var s := a.stack()
	if s == null or a == b:
		return false
	if b.mode == SlotView.Mode.EQUIPMENT:
		return a.mode == SlotView.Mode.INVENTORY and b.equipment.can_equip(s, b.slot)
	if a.mode == SlotView.Mode.EQUIPMENT:
		var t := b.stack()
		return t == null or a.equipment.can_equip(t, a.slot)
	return true


static func move(a: SlotView, b: SlotView, amount: int = -1) -> bool:
	if not can_move(a, b):
		return false
	if a.mode == SlotView.Mode.INVENTORY and b.mode == SlotView.Mode.INVENTORY:
		return Inventory.transfer(a.inventory, a.index, b.inventory, b.index, amount)
	if b.mode == SlotView.Mode.EQUIPMENT:
		var prev := b.equipment.equip(a.inventory.take_at(a.index))
		if prev:
			a.inventory.set_slot(a.index, prev)
		return true
	# equipamento -> inventário
	var t := b.stack()
	if t == null:
		b.inventory.set_slot(b.index, a.equipment.unequip(a.slot))
	else:
		var prev := a.equipment.equip(b.inventory.take_at(b.index))
		b.inventory.set_slot(b.index, prev)
	return true
