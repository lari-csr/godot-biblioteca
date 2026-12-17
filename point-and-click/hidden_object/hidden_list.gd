class_name HiddenList
extends Control
## Lista do que achar: nomes ou silhuetas. Os achados ficam riscados.

@export var columns: int = 5
@export var silhouettes: bool = false:
	set(v):
		silhouettes = v
		queue_redraw()

var items: Array[ItemData] = []
var found: Array[ItemData] = []


func entry_rect(i: int) -> Rect2:
	var rows := ceili(float(items.size()) / columns)
	var w := size.x / columns
	var h := size.y / maxi(rows, 1)
	return Rect2(Vector2(i % columns * w, i / columns * h), Vector2(w, h))


func entry_center(i: int) -> Vector2:
	return global_position + entry_rect(i).get_center()


func mark(it: ItemData) -> void:
	if not it in found:
		found.append(it)
		queue_redraw()


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.1, 0.08, 0.06, 0.95))
	draw_line(Vector2.ZERO, Vector2(size.x, 0), Color(0.9, 0.75, 0.45, 0.6), 1.0)
	var font := ThemeDB.fallback_font
	for i in items.size():
		var it := items[i]
		var r := entry_rect(i)
		var c := r.get_center()
		var done := it in found
		var col := Color(0.5, 0.45, 0.4) if done else Color(1, 0.95, 0.8)
		var line_w := 0.0
		if silhouettes:
			ItemIcon.draw_item(self, it, c, r.size.y * 0.7, Color(0.35, 0.3, 0.25) if done else Color(0.02, 0.02, 0.03))
			line_w = r.size.y * 0.7
			if not done:
				# Contorno claro para a silhueta aparecer no fundo escuro.
				ItemIcon.draw_item(self, it, c + Vector2(0, 0), r.size.y * 0.82, Color(0.9, 0.8, 0.6, 0.55))
				ItemIcon.draw_item(self, it, c, r.size.y * 0.7, Color(0.02, 0.02, 0.03))
		else:
			var w := font.get_string_size(it.display_name, HORIZONTAL_ALIGNMENT_LEFT, -1, 10).x
			draw_string(font, Vector2(c.x - w / 2.0, c.y + 4), it.display_name, HORIZONTAL_ALIGNMENT_LEFT, -1, 10, col)
			line_w = w
		if done:
			draw_line(Vector2(c.x - line_w / 2.0 - 3, c.y), Vector2(c.x + line_w / 2.0 + 3, c.y), Color(0.9, 0.3, 0.25), 2.0)
