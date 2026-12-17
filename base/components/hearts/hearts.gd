@tool
class_name Hearts
extends HBoxContainer
## Mostra a vida como corações cheios e vazios. Defina max_value e value.
## Usa imagens (e não o caractere ♥, que a fonte padrão não tem na versão web).

@export var full_texture: Texture2D:
	set(v):
		full_texture = v
		_refresh()
@export var empty_texture: Texture2D:
	set(v):
		empty_texture = v
		_refresh()
@export var max_value := 3:
	set(v):
		max_value = maxi(v, 0)
		value = mini(value, max_value)
		_refresh()
@export var value := 3:
	set(v):
		var lost := v < value
		value = clampi(v, 0, max_value)
		_refresh()
		if lost and is_node_ready() and not Engine.is_editor_hint():
			_pulse(value) # o coração que acabou de esvaziar
@export var heart_size := Vector2(32, 32):
	set(v):
		heart_size = v
		_refresh()


func _ready() -> void:
	_refresh()


func _refresh() -> void:
	if not is_node_ready():
		return
	while get_child_count() > max_value:
		var c := get_child(get_child_count() - 1)
		remove_child(c)
		c.queue_free()
	while get_child_count() < max_value:
		var r := TextureRect.new()
		r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		r.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		add_child(r)
	for i in get_child_count():
		var r := get_child(i) as TextureRect
		r.custom_minimum_size = heart_size
		r.texture = full_texture if i < value else empty_texture


func _pulse(index: int) -> void:
	if index < 0 or index >= get_child_count():
		return
	var r := get_child(index) as TextureRect
	r.pivot_offset = heart_size / 2.0
	r.scale = Vector2.ONE * 1.5
	create_tween().tween_property(r, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
