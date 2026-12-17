class_name Grid
extends RefCounted
## Grade reutilizável: célula <-> posição, vizinhos e limites.
## Células são Vector2i (coluna, linha). Posições em pixels, locais ao tabuleiro.

const UP := Vector2i(0, -1)
const RIGHT := Vector2i(1, 0)
const DOWN := Vector2i(0, 1)
const LEFT := Vector2i(-1, 0)
const DIRS4: Array[Vector2i] = [UP, RIGHT, DOWN, LEFT]
const DIRS8: Array[Vector2i] = [UP, Vector2i(1, -1), RIGHT, Vector2i(1, 1), DOWN, Vector2i(-1, 1), LEFT, Vector2i(-1, -1)]

var size: Vector2i
var cell_size: Vector2
## Canto de cima à esquerda da célula (0, 0).
var origin: Vector2


func _init(grid_size: Vector2i = Vector2i(1, 1), cell: Vector2 = Vector2(32, 32), top_left: Vector2 = Vector2.ZERO) -> void:
	size = grid_size
	cell_size = cell
	origin = top_left


## Cria uma grade com células quadradas que cabe em area, centralizada.
static func fit(grid_size: Vector2i, area: Rect2, max_cell: float = 64.0, gap: float = 0.0) -> Grid:
	var cell := minf(minf((area.size.x - gap) / grid_size.x, (area.size.y - gap) / grid_size.y), max_cell)
	cell = floorf(cell)
	var px := Vector2(grid_size) * cell
	return Grid.new(grid_size, Vector2(cell, cell), (area.position + (area.size - px) / 2.0).round())


func in_bounds(c: Vector2i) -> bool:
	return c.x >= 0 and c.y >= 0 and c.x < size.x and c.y < size.y


## Centro da célula.
func cell_to_pos(c: Vector2i) -> Vector2:
	return origin + (Vector2(c) + Vector2(0.5, 0.5)) * cell_size


func cell_rect(c: Vector2i) -> Rect2:
	return Rect2(origin + Vector2(c) * cell_size, cell_size)


## Célula que contém a posição (pode estar fora dos limites; confira com in_bounds).
func pos_to_cell(p: Vector2) -> Vector2i:
	var local := (p - origin) / cell_size
	return Vector2i(floori(local.x), floori(local.y))


func neighbors4(c: Vector2i) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for d in DIRS4:
		if in_bounds(c + d):
			out.append(c + d)
	return out


func neighbors8(c: Vector2i) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for d in DIRS8:
		if in_bounds(c + d):
			out.append(c + d)
	return out


func index(c: Vector2i) -> int:
	return c.y * size.x + c.x


func cell_of(i: int) -> Vector2i:
	return Vector2i(i % size.x, i / size.x)


func count() -> int:
	return size.x * size.y


func cells() -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for y in size.y:
		for x in size.x:
			out.append(Vector2i(x, y))
	return out


func pixel_rect() -> Rect2:
	return Rect2(origin, Vector2(size) * cell_size)


## Direção da grade mais próxima de um vetor (para arrastar).
static func dir_from_vector(v: Vector2) -> Vector2i:
	if v == Vector2.ZERO:
		return Vector2i.ZERO
	if absf(v.x) > absf(v.y):
		return RIGHT if v.x > 0 else LEFT
	return DOWN if v.y > 0 else UP
