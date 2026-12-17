class_name DungeonGenerator
extends RefCounted
## Gera o plano da masmorra a partir de uma semente (só dados, sem nós).
## - Salas numa grade, ligadas como uma árvore: sempre há caminho do início a qualquer sala.
## - O chefe fica na sala mais longe do início. A porta dele é trancada.
## - A chave fica numa sala que dá para alcançar sem passar pela porta trancada.
## - Uma sala de tesouro, o resto é de inimigos.

enum Kind { START, ENEMIES, TREASURE, KEY, BOSS }
const KIND_NAMES: Array[String] = ["Início", "Inimigos", "Tesouro", "Chave", "Chefe"]
const DIRS: Array[Vector2i] = [Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT, Vector2i.UP]


class RoomSpec:
	var cell: Vector2i
	var kind: Kind = Kind.ENEMIES
	## Salas vizinhas ligadas (direção -> célula).
	var links: Array[Vector2i] = []
	## Passos desde o início.
	var depth: int = 0


var seed_value: int
var room_count: int
var rooms: Dictionary = {}   # Vector2i -> RoomSpec
var start: Vector2i = Vector2i.ZERO
var boss: Vector2i
## A porta trancada: [sala antes, sala do chefe].
var locked: Array[Vector2i] = []
var rng := RandomNumberGenerator.new()


func _init(seed_in: int, count: int = 8) -> void:
	seed_value = seed_in
	room_count = maxi(count, 5)
	rng.seed = seed_in
	_grow()
	_assign()


## Cresce a partir do início: escolhe uma sala já feita e abre para um vizinho livre.
func _grow() -> void:
	var first := RoomSpec.new()
	first.cell = start
	rooms[start] = first
	var guard := 0
	while rooms.size() < room_count and guard < 1000:
		guard += 1
		var keys := rooms.keys()
		var from: Vector2i = keys[rng.randi_range(0, keys.size() - 1)]
		var dir: Vector2i = DIRS[rng.randi_range(0, 3)]
		var to := from + dir
		if rooms.has(to):
			continue
		# Evita amontoar: no máximo 2 vizinhos já existentes.
		var neigh := 0
		for d in DIRS:
			if rooms.has(to + d):
				neigh += 1
		if neigh > 1:
			continue
		var r := RoomSpec.new()
		r.cell = to
		r.depth = (rooms[from] as RoomSpec).depth + 1
		rooms[to] = r
		(rooms[from] as RoomSpec).links.append(to)
		r.links.append(from)


func _assign() -> void:
	(rooms[start] as RoomSpec).kind = Kind.START
	# Chefe: a sala mais funda que só tem uma ligação (ponta).
	var best: RoomSpec = null
	for r: RoomSpec in rooms.values():
		if r.cell == start or r.links.size() != 1:
			continue
		if best == null or r.depth > best.depth:
			best = r
	boss = best.cell
	best.kind = Kind.BOSS
	locked = [best.links[0], boss]
	# Chave: a ponta mais funda que não é o chefe (se não houver, a sala mais funda).
	var key_room: RoomSpec = null
	for r: RoomSpec in rooms.values():
		if r.kind != Kind.ENEMIES:
			continue
		var leaf := r.links.size() == 1
		if key_room == null or (leaf and key_room.links.size() != 1) \
				or (leaf == (key_room.links.size() == 1) and r.depth > key_room.depth):
			key_room = r
	key_room.kind = Kind.KEY
	# Tesouro: outra ponta, ou uma sala qualquer.
	var options: Array[RoomSpec] = []
	for r: RoomSpec in rooms.values():
		if r.kind == Kind.ENEMIES:
			options.append(r)
	if not options.is_empty():
		options.sort_custom(func(a: RoomSpec, b: RoomSpec) -> bool: return a.links.size() < b.links.size())
		options[0].kind = Kind.TREASURE


func room(cell: Vector2i) -> RoomSpec:
	return rooms.get(cell)


## Caminho de salas do início até a célula (pela árvore).
func path_to(cell: Vector2i) -> Array[Vector2i]:
	var prev := {start: start}
	var queue: Array[Vector2i] = [start]
	while not queue.is_empty():
		var c: Vector2i = queue.pop_front()
		if c == cell:
			break
		for n in (rooms[c] as RoomSpec).links:
			if not prev.has(n):
				prev[n] = c
				queue.append(n)
	var out: Array[Vector2i] = []
	if not prev.has(cell):
		return out
	var c := cell
	while c != start:
		out.push_front(c)
		c = prev[c]
	out.push_front(start)
	return out


## Dá para chegar na sala sem passar pela porta trancada?
func reachable_without_key(cell: Vector2i) -> bool:
	var path := path_to(cell)
	for i in path.size() - 1:
		if (path[i] == locked[0] and path[i + 1] == locked[1]) or (path[i] == locked[1] and path[i + 1] == locked[0]):
			return false
	return not path.is_empty()


func bounds() -> Rect2i:
	var r := Rect2i(start, Vector2i.ONE)
	for c: Vector2i in rooms.keys():
		r = r.expand(c).expand(c + Vector2i.ONE)
	return r
