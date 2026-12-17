class_name Torch
extends Node2D
## Tocha de chão com PointLight2D que treme. Fique de fora das paredes:
## uma luz dentro de um oclusor fica toda na sombra.

@export var flicker: float = 0.18
@export var flicker_speed: float = 1.0
@export var energy: float = 1.1
@export var light_color: Color = Color(1.0, 0.7, 0.4)

var _t: float = 0.0

@onready var _light: PointLight2D = $Light
@onready var _flame: Node2D = $Flame
@onready var _base_scale: float = _light.texture_scale


func _ready() -> void:
	add_to_group("lights")
	_light.color = light_color
	_t = randf() * 10.0


func _process(delta: float) -> void:
	_t += delta * flicker_speed
	var n := sin(_t * 11.0) * 0.5 + sin(_t * 6.3 + 1.7) * 0.35 + randf_range(-0.15, 0.15)
	_light.energy = energy * (1.0 + flicker * n)
	_light.texture_scale = _base_scale * (1.0 + flicker * 0.25 * n)
	_flame.scale = Vector2(1.0 - 0.08 * n, 1.0 + 0.2 * n)
