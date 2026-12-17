class_name SayBox
extends Label
## Texto curto na tela (descrição ou fala). Some sozinho; clique para pular.

## Segundos mínimos na tela, mais um tanto por letra.
@export var min_time: float = 1.6
@export var time_per_char: float = 0.045

var _tween: Tween


func _ready() -> void:
	horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var ls := LabelSettings.new()
	ls.font_size = 10
	ls.font_color = Color(1, 0.97, 0.85)
	ls.outline_size = 4
	ls.outline_color = Color(0, 0, 0, 0.9)
	label_settings = ls
	modulate.a = 0.0


func say(t: String) -> void:
	text = t
	if _tween:
		_tween.kill()
	modulate.a = 1.0
	_tween = create_tween()
	_tween.tween_interval(min_time + time_per_char * t.length())
	_tween.tween_property(self, "modulate:a", 0.0, 0.3)


func is_showing() -> bool:
	return modulate.a > 0.01


func skip() -> void:
	if _tween:
		_tween.kill()
	modulate.a = 0.0
