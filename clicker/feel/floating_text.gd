class_name FloatingText
extends Control
## Números/textos que sobem e somem (ex.: "+15" a cada clique).
## Ocupa a tela toda sem bloquear o mouse.

@export var rise: float = 90.0
@export var duration: float = 0.9
@export var font_size: int = 26
@export var spread: float = 45.0
## Limite de textos ao mesmo tempo (os mais velhos somem).
@export var max_labels: int = 40


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_FULL_RECT)


func spawn(global_pos: Vector2, text: String, color: Color = Color.WHITE, size_scale: float = 1.0) -> void:
	if get_child_count() >= max_labels:
		get_child(0).queue_free()
	var l := Label.new()
	l.text = text
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.add_theme_font_size_override("font_size", int(font_size * size_scale))
	l.add_theme_color_override("font_color", color)
	l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.8))
	l.add_theme_constant_override("outline_size", 6)
	add_child(l)
	l.reset_size()
	var start := global_pos - global_position - l.size / 2.0 + Vector2(randf_range(-spread, spread), -10.0)
	l.position = start
	l.pivot_offset = l.size / 2.0
	l.scale = Vector2(0.6, 0.6)
	var tw := l.create_tween().set_parallel()
	tw.tween_property(l, "scale", Vector2.ONE, 0.15).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(l, "position:y", start.y - rise, duration).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(l, "modulate:a", 0.0, duration * 0.5).set_delay(duration * 0.5)
	tw.chain().tween_callback(l.queue_free)
