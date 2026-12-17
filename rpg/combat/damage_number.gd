class_name DamageNumber
extends Label
## Número que sobe e some no mundo. DamageNumber.spawn(pai, posição, texto, cor).


static func spawn(parent: Node, pos: Vector2, text_value: String, color: Color = Color.WHITE) -> void:
	var l := DamageNumber.new()
	l.text = text_value
	l.add_theme_color_override("font_color", color)
	l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.8))
	l.add_theme_constant_override("outline_size", 4)
	l.add_theme_font_size_override("font_size", 16)
	l.z_index = 50
	parent.add_child(l)
	l.reset_size()
	l.position = pos - l.size / 2.0 + Vector2(randf_range(-8, 8), -20)
	var tw := l.create_tween().set_parallel()
	tw.tween_property(l, "position:y", l.position.y - 30.0, 0.7).set_ease(Tween.EASE_OUT)
	tw.tween_property(l, "modulate:a", 0.0, 0.35).set_delay(0.35)
	tw.chain().tween_callback(l.queue_free)
