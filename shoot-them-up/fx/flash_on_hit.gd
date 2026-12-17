class_name FlashOnHit
extends Node
## Faz o `target` (e os filhos dele) piscar branco: flash().
## Põe um shader no target; os filhos usam o material do pai.

@export var target: CanvasItem
@export var color := Color.WHITE
## Duração de cada piscada (s).
@export var duration := 0.06

var _mat: ShaderMaterial
var _left := 0.0


func _ready() -> void:
	if target == null:
		target = get_parent() as CanvasItem
	_mat = ShaderMaterial.new()
	_mat.shader = preload("res://fx/flash.gdshader")
	_mat.set_shader_parameter(&"flash_color", color)
	target.material = _mat
	_share(target)


func _share(n: Node) -> void:
	for c in n.get_children():
		var ci := c as CanvasItem
		# Quem já tem material próprio (outra parte que pisca sozinha) fica de fora.
		if ci and ci.material == null:
			ci.use_parent_material = true
			_share(ci)


func flash(time := -1.0) -> void:
	_left = duration if time < 0.0 else time
	_mat.set_shader_parameter(&"amount", 1.0)


func _process(delta: float) -> void:
	if _left > 0.0:
		_left -= delta
		if _left <= 0.0:
			_mat.set_shader_parameter(&"amount", 0.0)
