class_name BuildGrid
extends Node
## Lê o TileMapLayer e guarda o que está ocupado.
## Cada tile tem os dados "buildable" (pode construir) e "walkable" (inimigo anda).

signal changed(cell: Vector2i)

@export var ground: TileMapLayer
@export var buildable_layer: String = "buildable"
@export var walkable_layer: String = "walkable"

var _occupied: Dictionary = {}   # Vector2i -> Node


func cell_size() -> Vector2:
	return Vector2(ground.tile_set.tile_size)


## Retângulo de células do mapa.
func bounds() -> Rect2i:
	return ground.get_used_rect()


func in_bounds(cell: Vector2i) -> bool:
	return bounds().has_point(cell)


## Posição (local do mapa) para célula.
func cell_at(pos: Vector2) -> Vector2i:
	return ground.local_to_map(pos - ground.position)


## Centro da célula (local do mapa).
func center(cell: Vector2i) -> Vector2:
	return ground.map_to_local(cell) + ground.position


func tile_flag(cell: Vector2i, layer: String) -> bool:
	var td := ground.get_cell_tile_data(cell)
	return td != null and bool(td.get_custom_data(layer))


func tile_buildable(cell: Vector2i) -> bool:
	return tile_flag(cell, buildable_layer)


func tile_walkable(cell: Vector2i) -> bool:
	return tile_flag(cell, walkable_layer)


func is_free(cell: Vector2i) -> bool:
	return not _occupied.has(cell)


## Pode construir aqui pelo tile e pela ocupação (sem checar rotas).
func can_build(cell: Vector2i) -> bool:
	return in_bounds(cell) and tile_buildable(cell) and is_free(cell)


func occupant(cell: Vector2i) -> Node:
	return _occupied.get(cell)


func occupy(cell: Vector2i, node: Node) -> void:
	_occupied[cell] = node
	changed.emit(cell)


func release(cell: Vector2i) -> void:
	_occupied.erase(cell)
	changed.emit(cell)


## Troca os tiles por baixo de uma linha (ex.: o caminho de um Path2D).
## points em coordenadas locais do pai do TileMapLayer.
static func paint_line(layer: TileMapLayer, points: PackedVector2Array, source_id: int, atlas: Vector2i) -> void:
	var used := layer.get_used_rect()
	for i in points.size() - 1:
		var a := points[i]
		var b := points[i + 1]
		var steps := int(ceil(a.distance_to(b) / 8.0)) + 1
		for s in steps + 1:
			var c := layer.local_to_map(a.lerp(b, float(s) / steps) - layer.position)
			if used.has_point(c):
				layer.set_cell(c, source_id, atlas)
