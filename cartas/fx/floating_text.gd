class_name FloatingText
extends Node2D
## Número (ou texto) que sobe e some. Uso: FloatingText.spawn(pai, posição, "-6", cor).

var text: String = ""
var color: Color = Color.WHITE
var font_size: int = 28


static func spawn(parent: Node, global_pos: Vector2, p_text: String, p_color: Color, size: int = 28) -> FloatingText:
	var f := FloatingText.new()
	f.text = p_text
	f.color = p_color
	f.font_size = size
	f.z_index = 200
	parent.add_child(f)
	f.global_position = global_pos + Vector2(randf_range(-14, 14), 0)
	f.scale = Vector2.ONE * 0.4
	var tw := f.create_tween()
	tw.tween_property(f, "scale", Vector2.ONE * 1.2, 0.12).set_trans(Tween.TRANS_BACK)
	tw.tween_property(f, "scale", Vector2.ONE, 0.08)
	tw.parallel().tween_property(f, "position:y", f.position.y - 70, 0.9).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	tw.parallel().tween_property(f, "modulate:a", 0.0, 0.4).set_delay(0.55)
	tw.tween_callback(f.queue_free)
	return f


func _draw() -> void:
	var font := ThemeDB.fallback_font
	draw_string_outline(font, Vector2(-60, 0), text, HORIZONTAL_ALIGNMENT_CENTER, 120, font_size, 6, Color(0, 0, 0, 0.85))
	draw_string(font, Vector2(-60, 0), text, HORIZONTAL_ALIGNMENT_CENTER, 120, font_size, color)
