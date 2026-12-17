class_name Inventory
extends Node
## Inventário em grade: `size` espaços, cada um com uma ItemStack ou null.
## Serve para a mochila, baús e o que mais guardar itens.

signal changed

@export var size: int = 24:
	set(v):
		size = v
		slots.resize(size)

var slots: Array[ItemStack] = []


func _init() -> void:
	slots.resize(size)


func get_slot(i: int) -> ItemStack:
	return slots[i] if i >= 0 and i < slots.size() else null


func set_slot(i: int, s: ItemStack) -> void:
	slots[i] = s if s and s.count > 0 else null
	changed.emit()


## Adiciona `count` unidades. Equipamentos ganham atributos sorteados. Devolve a sobra.
func add_item(item: ItemData, count: int = 1) -> int:
	if item.stackable:
		return add_stack(ItemStack.create(item, count))
	var left := count
	while left > 0:
		if add_stack(ItemStack.create(item, 1)) > 0:
			break
		left -= 1
	return left


## Adiciona uma pilha pronta (junta com as iguais primeiro). Devolve a sobra.
func add_stack(s: ItemStack) -> int:
	var left := s.count
	if s.item.stackable and s.stats.is_empty():
		for i in slots.size():
			var o := slots[i]
			if o and o.can_stack_with(s) and o.space() > 0:
				var n := mini(o.space(), left)
				o.count += n
				left -= n
				if left == 0:
					break
	while left > 0:
		var e := first_empty()
		if e < 0:
			break
		var n := mini(left, s.item.max_stack if s.item.stackable else 1)
		slots[e] = s.copy(n)
		left -= n
	changed.emit()
	return left


func first_empty() -> int:
	for i in slots.size():
		if slots[i] == null:
			return i
	return -1


func free_slots() -> int:
	var n := 0
	for s in slots:
		if s == null:
			n += 1
	return n


func count_item(item: ItemData) -> int:
	var n := 0
	for s in slots:
		if s and s.item == item:
			n += s.count
	return n


func has_item(item: ItemData, n: int = 1) -> bool:
	return count_item(item) >= n


## Tira `n` unidades (das últimas pilhas para as primeiras). false se não tem o bastante.
func remove_item(item: ItemData, n: int = 1) -> bool:
	if not has_item(item, n):
		return false
	for i in range(slots.size() - 1, -1, -1):
		var s := slots[i]
		if s and s.item == item:
			var take := mini(s.count, n)
			s.count -= take
			n -= take
			if s.count <= 0:
				slots[i] = null
			if n == 0:
				break
	changed.emit()
	return true


## Tira de um espaço. n < 0 = tudo. Devolve o que saiu.
func take_at(i: int, n: int = -1) -> ItemStack:
	var s := slots[i]
	if s == null:
		return null
	if n < 0 or n >= s.count:
		slots[i] = null
		changed.emit()
		return s
	s.count -= n
	changed.emit()
	return s.copy(n)


## Cabe `n` desse item?
func can_fit(item: ItemData, n: int = 1) -> bool:
	var room := 0
	for s in slots:
		if s == null:
			room += item.max_stack if item.stackable else 1
		elif item.stackable and s.item == item and s.stats.is_empty():
			room += s.space()
		if room >= n:
			return true
	return false


## Move de um espaço para outro (pode ser outro inventário).
## amount < 0 = pilha toda. Destino vazio: move/divide. Mesmo item: junta. Diferente: troca.
static func transfer(src: Inventory, si: int, dst: Inventory, di: int, amount: int = -1) -> bool:
	var a := src.get_slot(si)
	if a == null or (src == dst and si == di):
		return false
	var n := a.count if amount < 0 else mini(amount, a.count)
	var b := dst.get_slot(di)
	if b == null:
		dst.slots[di] = src.take_at(si, n)
	elif b.can_stack_with(a):
		var k := mini(n, b.space())
		if k <= 0:
			return false
		b.count += k
		src.take_at(si, k)
	elif n == a.count:
		src.slots[si] = b
		dst.slots[di] = a
	else:
		return false
	src.changed.emit()
	if dst != src:
		dst.changed.emit()
	return true


func clear() -> void:
	for i in slots.size():
		slots[i] = null
	changed.emit()


func to_dict() -> Dictionary:
	var arr: Array = []
	for s in slots:
		arr.append(s.to_dict() if s else null)
	return {"slots": arr}


func from_dict(d: Dictionary) -> void:
	clear()
	var arr: Array = d.get("slots", [])
	for i in mini(arr.size(), slots.size()):
		if arr[i] is Dictionary:
			slots[i] = ItemStack.from_dict(arr[i])
	changed.emit()
