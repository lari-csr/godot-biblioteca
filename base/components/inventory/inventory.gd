class_name Inventory
extends Node
## Inventário simples: lista de itens com quantidade.
## Uso: adicione como filho do jogador (ou da fase) e conecte "changed" na interface.

signal changed
signal item_added(item: ItemData, amount: int)
signal item_removed(item: ItemData, amount: int)

@export var max_slots := 8 ## Quantos tipos de item cabem.

var slots: Array[Dictionary] = [] ## Cada slot: {"item": ItemData, "amount": int}


## Devolve false se não couber.
func add_item(item: ItemData, amount := 1) -> bool:
	var slot := _find(item.id)
	if slot.is_empty():
		if slots.size() >= max_slots:
			return false
		slots.append({"item": item, "amount": mini(amount, item.max_stack)})
	else:
		slot.amount = mini(slot.amount + amount, item.max_stack)
	item_added.emit(item, amount)
	changed.emit()
	return true


func remove_item(id: StringName, amount := 1) -> bool:
	var slot := _find(id)
	if slot.is_empty() or slot.amount < amount:
		return false
	slot.amount -= amount
	if slot.amount <= 0:
		slots.erase(slot)
	item_removed.emit(slot.item, amount)
	changed.emit()
	return true


func has_item(id: StringName, amount := 1) -> bool:
	return count(id) >= amount


func count(id: StringName) -> int:
	var slot := _find(id)
	return 0 if slot.is_empty() else slot.amount


func clear() -> void:
	slots.clear()
	changed.emit()


## Para salvar: lista de [caminho do .tres, quantidade].
func to_save() -> Array:
	var out := []
	for s in slots:
		out.append([s.item.resource_path, s.amount])
	return out


func from_save(data: Array) -> void:
	slots.clear()
	for entry in data:
		var item := load(entry[0]) as ItemData
		if item:
			slots.append({"item": item, "amount": int(entry[1])})
	changed.emit()


func _find(id: StringName) -> Dictionary:
	for s in slots:
		if s.item.id == id:
			return s
	return {}
