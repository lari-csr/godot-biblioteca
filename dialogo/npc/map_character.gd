class_name MapCharacter
extends Node2D
## Desenho de um personagem no mapa visto de cima (corpo + rosto do retrato).

@export var character: CharacterData:
	set(v):
		character = v
		queue_redraw()
@export var mood: String = "normal":
	set(v):
		mood = v
		queue_redraw()
@export var radius: float = 18.0

var _bob: float = 0.0
var walking: bool = false


func _process(delta: float) -> void:
	if walking:
		_bob += delta * 12.0
		queue_redraw()


func _draw() -> void:
	if not character:
		return
	var y := -absf(sin(_bob)) * 3.0 if walking else 0.0
	draw_set_transform(Vector2(0, 14), 0.0, Vector2(1, 0.35))
	draw_circle(Vector2.ZERO, radius, Color(0, 0, 0, 0.3))
	draw_set_transform(Vector2.ZERO)
	draw_rect(Rect2(-radius * 0.7, y - 4, radius * 1.4, radius), character.shirt_color)
	Portrait.draw_face(self, character, mood, Vector2(0, y - radius * 0.8), radius * 0.9)
