extends CanvasLayer
## Autoload "Transition": troca de cena com fade para preto.

signal finished

@export var fade_time := 0.35 ## Duração de cada metade do fade (segundos).
@export var color := Color.BLACK

@onready var _rect: ColorRect = $Fade

var busy := false


func _ready() -> void:
	layer = 100
	process_mode = Node.PROCESS_MODE_ALWAYS
	_rect.color = color
	_rect.modulate.a = 0.0
	_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE


func change_scene(path: String) -> void:
	if busy:
		return
	busy = true
	_rect.mouse_filter = Control.MOUSE_FILTER_STOP # bloqueia cliques durante o fade
	await _fade(1.0)
	get_tree().paused = false
	get_tree().change_scene_to_file(path)
	await get_tree().scene_changed
	await _fade(0.0)
	_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	busy = false
	finished.emit()


func reload_scene() -> void:
	change_scene(get_tree().current_scene.scene_file_path)


func _fade(to: float) -> void:
	var tw := create_tween()
	tw.tween_property(_rect, "modulate:a", to, fade_time)
	await tw.finished
