class_name Base
extends Node2D
## Base do jogador: tem vidas. Cada inimigo que chega tira vida.

signal damaged(amount: int, lives: int)
signal destroyed

@export var max_lives: int = 20
@export var color: Color = Color(0.35, 0.55, 0.95)

var lives: int
var _flash := 0.0


func _ready() -> void:
	lives = max_lives
	z_index = 2


func take(amount: int) -> void:
	if lives <= 0:
		return
	lives = maxi(0, lives - amount)
	_flash = 1.0
	damaged.emit(amount, lives)
	if lives == 0:
		destroyed.emit()


## Fração das vidas que sobrou (0 a 1).
func ratio() -> float:
	return float(lives) / float(max_lives)


## Estrelas ao vencer: 3 com ≥ three_stars das vidas, 2 com ≥ two_stars, senão 1. Sem vidas: 0.
func stars(three_stars: float = 0.8, two_stars: float = 0.4) -> int:
	if lives <= 0:
		return 0
	if ratio() >= three_stars:
		return 3
	return 2 if ratio() >= two_stars else 1


func _process(delta: float) -> void:
	if _flash > 0.0:
		_flash = maxf(0.0, _flash - delta * 3.0)
		queue_redraw()


func _draw() -> void:
	var c := color.lerp(Color(1, 0.3, 0.3), _flash)
	# castelo: corpo + 3 ameias + porta
	draw_rect(Rect2(-22, -16, 44, 34), c.darkened(0.25))
	for x in [-22, -6, 10]:
		draw_rect(Rect2(x, -26, 12, 12), c.darkened(0.25))
	draw_rect(Rect2(-22, -16, 44, 6), c)
	draw_rect(Rect2(-7, 4, 14, 14), Color(0.15, 0.12, 0.1))
	draw_line(Vector2(0, -26), Vector2(0, -42), Color(0.9, 0.9, 0.9), 2.0)
	draw_colored_polygon(PackedVector2Array([Vector2(0, -42), Vector2(14, -37), Vector2(0, -32)]), Color(1, 0.85, 0.3))
