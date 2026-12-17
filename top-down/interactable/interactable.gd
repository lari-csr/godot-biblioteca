class_name Interactable
extends Area2D
## Algo com que o jogador interage. Fica na camada 7 "interagir".
## Quando está em foco, mostra o aviso do botão logo acima.

signal interacted(by: Node2D)

@export var enabled: bool = true:
	set(value):
		enabled = value
		if not enabled:
			set_focused(false)
## Texto do aviso (a tecla de interagir).
@export var prompt_text: String = "E"
@export var prompt_offset: Vector2 = Vector2(0, -24)

var _prompt: Node2D
var _time: float = 0.0


func _ready() -> void:
	_prompt = _make_prompt()
	add_child(_prompt)
	_prompt.visible = false


func set_focused(focused: bool) -> void:
	if _prompt:
		_prompt.visible = focused and enabled


func interact(by: Node2D) -> void:
	if enabled:
		interacted.emit(by)


func _process(delta: float) -> void:
	if _prompt and _prompt.visible:
		_time += delta
		_prompt.position = prompt_offset + Vector2(0, roundf(sin(_time * 6.0)))


func _make_prompt() -> Node2D:
	var root := Node2D.new()
	root.z_index = 50
	# Sem luz: o aviso aparece mesmo em sala escura.
	var unshaded := CanvasItemMaterial.new()
	unshaded.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	root.material = unshaded
	var bg := ColorRect.new()
	bg.color = Color(0.08, 0.08, 0.12, 0.9)
	bg.size = Vector2(11, 11)
	bg.position = Vector2(-5.5, -5.5)
	bg.use_parent_material = true
	root.add_child(bg)
	var label := Label.new()
	label.text = prompt_text
	var settings := LabelSettings.new()
	settings.font_size = 8
	settings.font_color = Color(1, 0.92, 0.5)
	label.label_settings = settings
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.size = Vector2(20, 12)
	label.position = Vector2(-10, -6.5)
	label.use_parent_material = true
	root.add_child(label)
	return root
