class_name FloorButton
extends Area2D
## Botão de chão: fica apertado enquanto algo está em cima.
## Máscara: 2 "jogador" e 4 "caixa". Ligue pressed_changed em set_open(bool) da porta.

signal pressed_changed(is_pressed: bool)

## Depois de apertado uma vez, não solta mais.
@export var stay_pressed: bool = false

var is_pressed: bool = false


func _physics_process(_delta: float) -> void:
	if stay_pressed and is_pressed:
		return
	var now := has_overlapping_bodies()
	if now != is_pressed:
		is_pressed = now
		$Up.visible = not is_pressed
		$Down.visible = is_pressed
		pressed_changed.emit(is_pressed)
