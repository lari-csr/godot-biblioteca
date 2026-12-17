class_name LevelMap
extends Node2D
## Uma fase: só o mapa e os dados. A cena main.tscn monta o jogo em volta.
## Filhos esperados:
## - Ground (TileMapLayer)  - Paths (Path2D filhos)  - Spawns (Marker2D filhos)  - Base

@export var title: String = "Fase"
## Sem caminho fixo: os inimigos acham a rota e as torres viram paredes.
@export var maze_mode: bool = false
@export var waves: Array[WaveData] = []
@export var start_money: int = 250
@export var time_between_waves: float = 15.0
## Pinta o tile de caminho por baixo de cada Path2D ao abrir a fase.
@export var paint_paths: bool = true
@export var path_source: int = 0
@export var path_atlas: Vector2i = Vector2i(1, 0)

@onready var ground: TileMapLayer = $Ground
@onready var base: Base = $Base


func _ready() -> void:
	if paint_paths and not maze_mode:
		paint()


## Pinta os caminhos (o build_data também chama, para ver no editor).
func paint() -> void:
	var g: TileMapLayer = get_node("Ground")
	for i in path_count():
		BuildGrid.paint_line(g, path_points(i), path_source, path_atlas)


func paths() -> Array[Path2D]:
	var out: Array[Path2D] = []
	var holder := get_node_or_null("Paths")
	if holder:
		for c in holder.get_children():
			if c is Path2D:
				out.append(c)
	return out


func spawns() -> Array[Marker2D]:
	var out: Array[Marker2D] = []
	var holder := get_node_or_null("Spawns")
	if holder:
		for c in holder.get_children():
			if c is Marker2D:
				out.append(c)
	return out


## Quantas entradas a fase tem (caminhos ou pontos de entrada).
func entry_count() -> int:
	return spawns().size() if maze_mode else paths().size()


func path_count() -> int:
	return paths().size()


## Pontos do caminho i em coordenadas locais da fase.
func path_points(i: int) -> PackedVector2Array:
	var p := paths()[i % path_count()]
	var out := PackedVector2Array()
	for pt in p.curve.get_baked_points():
		out.append(p.transform * pt)
	return out


## Onde a entrada i começa.
func entry_position(i: int) -> Vector2:
	if maze_mode:
		var s := spawns()
		return s[i % s.size()].position
	return path_points(i)[0]
