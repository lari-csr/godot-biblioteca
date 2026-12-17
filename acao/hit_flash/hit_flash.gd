class_name HitFlash
extends Node
## Faz o alvo (e os filhos dele) piscar branco. Chame flash().

const SHADER := preload("res://hit_flash/hit_flash.gdshader")

## O desenho que pisca. Os filhos dele usam o mesmo material.
@export var target: CanvasItem
@export var enabled: bool = true
@export var duration: float = 0.15
@export var color: Color = Color.WHITE

var _material: ShaderMaterial
var _tween: Tween


func _ready() -> void:
	add_to_group("hit_flash")
	if not target:
		push_warning("HitFlash sem target.")
		return
	_material = ShaderMaterial.new()
	_material.shader = SHADER
	_material.set_shader_parameter("flash_color", color)
	target.material = _material
	for child in target.find_children("*", "CanvasItem", true, false):
		(child as CanvasItem).use_parent_material = true


func flash() -> void:
	if not enabled or not _material:
		return
	if _tween:
		_tween.kill()
	_material.set_shader_parameter("flash", 1.0)
	_tween = create_tween()
	_tween.tween_property(_material, "shader_parameter/flash", 0.0, duration).set_delay(duration * 0.4)
