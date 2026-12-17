class_name Equipment
extends Node
## Espaços de equipamento (cabeça, corpo, arma, acessório).
## Soma os atributos dos itens e manda para o CharacterStats (fonte &"equip").

signal changed(slot: int)

@export var stats: CharacterStats

const SLOTS: Array[int] = [ItemData.Slot.HEAD, ItemData.Slot.BODY, ItemData.Slot.WEAPON, ItemData.Slot.ACCESSORY]

var slots: Dictionary = {}  ## ItemData.Slot -> ItemStack


func get_item(slot: int) -> ItemStack:
	return slots.get(slot)


func can_equip(s: ItemStack, slot: int = -1) -> bool:
	if s == null or not s.item.is_equipment():
		return false
	return slot < 0 or s.item.slot == slot


## Equipa e devolve o que estava no lugar (ou null).
func equip(s: ItemStack) -> ItemStack:
	if not can_equip(s):
		return s
	var prev: ItemStack = slots.get(s.item.slot)
	slots[s.item.slot] = s
	_apply()
	changed.emit(s.item.slot)
	return prev


func unequip(slot: int) -> ItemStack:
	var prev: ItemStack = slots.get(slot)
	slots.erase(slot)
	_apply()
	changed.emit(slot)
	return prev


func slot_bonuses(slot: int) -> Dictionary:
	var s: ItemStack = slots.get(slot)
	return s.stats.duplicate() if s else {}


func bonuses() -> Dictionary:
	var total := {}
	for slot in slots:
		var s: ItemStack = slots[slot]
		for k in s.stats:
			total[k] = float(total.get(k, 0.0)) + float(s.stats[k])
	return total


func _apply() -> void:
	if stats:
		stats.set_modifier(&"equip", bonuses())


func to_dict() -> Dictionary:
	var d := {}
	for slot in slots:
		d[str(slot)] = (slots[slot] as ItemStack).to_dict()
	return {"slots": d}


func from_dict(d: Dictionary) -> void:
	slots.clear()
	var sd: Dictionary = d.get("slots", {})
	for k in sd:
		var s := ItemStack.from_dict(sd[k])
		if s:
			slots[int(k)] = s
	_apply()
	for slot in SLOTS:
		changed.emit(slot)
