class_name FitLabel
extends Label
## Label que diminui a fonte até o texto caber no tamanho dela.

@export var max_font_size: int = 14
@export var min_font_size: int = 7
## Desligado: uma linha só (encolhe pela largura).
@export var wrap: bool = true


func _ready() -> void:
	autowrap_mode = TextServer.AUTOWRAP_WORD_SMART if wrap else TextServer.AUTOWRAP_OFF
	clip_text = true
	resized.connect(fit)
	fit()


func set_fit_text(t: String) -> void:
	text = t
	fit()


func fit() -> void:
	var font := get_theme_font("font")
	var s := max_font_size
	while s > min_font_size:
		if wrap:
			if font.get_multiline_string_size(text, horizontal_alignment, size.x, s).y <= size.y:
				break
		elif font.get_string_size(text, horizontal_alignment, -1, s).x <= size.x:
			break
		s -= 1
	add_theme_font_size_override("font_size", s)
