class_name Energy
extends Node2D
## Energia por turno: enche no começo do turno, cada carta gasta.
## Também desenha o contador (círculo com "2/3").

signal changed(current: int, maximum: int)

@export var maximum: int = 3
@export var color: Color = Color(0.3, 0.75, 0.95)

var current: int = 0


func refill() -> void:
	current = maximum
	_changed()


func can_spend(n: int) -> bool:
	return n <= current


func spend(n: int) -> bool:
	if n > current:
		return false
	current -= n
	_changed()
	return true


func gain(n: int) -> void:
	current += n
	_changed()


func _changed() -> void:
	changed.emit(current, maximum)
	queue_redraw()


func _draw() -> void:
	draw_circle(Vector2.ZERO, 36, Color(0, 0, 0, 0.6))
	draw_circle(Vector2.ZERO, 32, color.darkened(0.4))
	draw_circle(Vector2.ZERO, 26, color if current > 0 else color.darkened(0.6))
	var font := ThemeDB.fallback_font
	var t := "%d/%d" % [current, maximum]
	draw_string_outline(font, Vector2(-40, 8), t, HORIZONTAL_ALIGNMENT_CENTER, 80, 22, 4, Color(0, 0, 0, 0.8))
	draw_string(font, Vector2(-40, 8), t, HORIZONTAL_ALIGNMENT_CENTER, 80, 22, Color.WHITE)
