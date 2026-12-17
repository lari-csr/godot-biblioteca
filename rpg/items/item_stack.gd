class_name ItemStack
extends RefCounted
## Item de verdade no inventário: qual item, quantos e os atributos sorteados.

var item: ItemData
var count: int = 1
## Atributos sorteados (só equipamentos).
var stats: Dictionary = {}


## Cria a pilha e sorteia os atributos dentro das faixas do item.
static func create(p_item: ItemData, p_count: int = 1, rng: RandomNumberGenerator = null) -> ItemStack:
	var s := ItemStack.new()
	s.item = p_item
	s.count = p_count
	for k in p_item.stat_ranges:
		var r: Vector2 = p_item.stat_ranges[k]
		s.stats[k] = float(rng.randi_range(int(r.x), int(r.y)) if rng else randi_range(int(r.x), int(r.y)))
	return s


func can_stack_with(o: ItemStack) -> bool:
	return o != null and o.item == item and item.stackable and stats.is_empty() and o.stats.is_empty()


func space() -> int:
	return (item.max_stack if item.stackable else 1) - count


## Cópia com outra quantidade (mesmos atributos).
func copy(p_count: int = -1) -> ItemStack:
	var s := ItemStack.new()
	s.item = item
	s.count = count if p_count < 0 else p_count
	s.stats = stats.duplicate()
	return s


## Quanto vale o sorteio de 0 a 1 (0 = pior, 1 = melhor). Para mostrar "qualidade".
func quality() -> float:
	if item.stat_ranges.is_empty():
		return 1.0
	var total := 0.0
	for k in item.stat_ranges:
		var r: Vector2 = item.stat_ranges[k]
		total += 1.0 if r.y <= r.x else (float(stats.get(k, r.x)) - r.x) / (r.y - r.x)
	return total / item.stat_ranges.size()


func to_dict() -> Dictionary:
	return {"path": item.resource_path, "count": count, "stats": stats.duplicate()}


static func from_dict(d: Dictionary) -> ItemStack:
	var path := str(d.get("path", ""))
	if path == "" or not ResourceLoader.exists(path):
		return null
	var s := ItemStack.new()
	s.item = load(path)
	s.count = int(d.get("count", 1))
	var st: Dictionary = d.get("stats", {})
	for k in st:
		s.stats[StringName(k)] = float(st[k])
	return s
