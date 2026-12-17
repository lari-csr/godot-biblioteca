class_name MazeRouter
extends Node
## Modo labirinto: acha a rota pela grade com AStarGrid2D.
## Torres e tiles não andáveis bloqueiam. Avisa quando a grade muda.

signal routes_changed

@export var grid: BuildGrid
## Permite andar na diagonal (sem cortar quinas).
@export var diagonal: bool = false

var astar := AStarGrid2D.new()


func _ready() -> void:
	rebuild()
	grid.changed.connect(_on_grid_changed)


## Monta a grade inteira de novo (chame se trocar tiles).
func rebuild() -> void:
	astar.region = grid.bounds()
	astar.cell_size = grid.cell_size()
	astar.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES if diagonal else AStarGrid2D.DIAGONAL_MODE_NEVER
	astar.update()
	var r := astar.region
	for x in range(r.position.x, r.end.x):
		for y in range(r.position.y, r.end.y):
			var c := Vector2i(x, y)
			astar.set_point_solid(c, _blocked(c))
	routes_changed.emit()


func _blocked(c: Vector2i) -> bool:
	return not grid.tile_walkable(c) or not grid.is_free(c)


func _on_grid_changed(c: Vector2i) -> void:
	if astar.is_in_boundsv(c):
		astar.set_point_solid(c, _blocked(c))
	routes_changed.emit()


## Rota de célula a célula, em posições (centros). Vazia se não houver.
func route(from: Vector2i, to: Vector2i) -> PackedVector2Array:
	var out := PackedVector2Array()
	if not astar.is_in_boundsv(from) or not astar.is_in_boundsv(to):
		return out
	for c in astar.get_id_path(from, to):
		out.append(grid.center(c))
	return out


func has_route(from: Vector2i, to: Vector2i) -> bool:
	return astar.is_in_boundsv(from) and not astar.get_id_path(from, to).is_empty()


## Rota como ficaria se a célula fosse bloqueada (prévia ao construir).
func route_if_blocked(cell: Vector2i, from: Vector2i, to: Vector2i) -> PackedVector2Array:
	var was := astar.is_point_solid(cell)
	astar.set_point_solid(cell, true)
	var r := route(from, to)
	astar.set_point_solid(cell, was)
	return r


## true se bloquear a célula fecha o caminho de algum ponto até o destino.
func would_block(cell: Vector2i, starts: Array[Vector2i], goal: Vector2i) -> bool:
	if cell == goal or starts.has(cell):
		return true
	var was := astar.is_point_solid(cell)
	astar.set_point_solid(cell, true)
	var blocked := false
	for s in starts:
		if s != cell and not has_route(s, goal):
			blocked = true
			break
	astar.set_point_solid(cell, was)
	return blocked
