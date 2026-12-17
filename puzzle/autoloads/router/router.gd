extends Node
## Troca de telas com um escurecimento rápido, e guarda qual puzzle e fase abrir.

const MENU := "res://menu/main_menu.tscn"
const LEVELS := "res://menu/level_select.tscn"
const SHELL := "res://common/shell/puzzle_shell.tscn"

var puzzle: PuzzleInfo
var level_index: int = 0

var _fade: ColorRect
var _busy: bool = false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var layer := CanvasLayer.new()
	layer.layer = 100
	add_child(layer)
	_fade = ColorRect.new()
	_fade.color = Color(0.05, 0.05, 0.08, 0.0)
	_fade.set_anchors_preset(Control.PRESET_FULL_RECT)
	_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(_fade)


func open_menu() -> void:
	_go(MENU)


func open_levels(info: PuzzleInfo) -> void:
	puzzle = info
	_go(LEVELS)


func play(info: PuzzleInfo, index: int) -> void:
	puzzle = info
	level_index = index
	_go(SHELL)


func _go(path: String) -> void:
	if _busy:
		return
	_busy = true
	var tw := create_tween()
	tw.tween_property(_fade, "color:a", 1.0, 0.15)
	await tw.finished
	get_tree().paused = false
	get_tree().change_scene_to_file(path)
	tw = create_tween()
	tw.tween_property(_fade, "color:a", 0.0, 0.2)
	await tw.finished
	_busy = false
