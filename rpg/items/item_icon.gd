class_name ItemIcon
## Desenha o ícone de um item com formas simples. ItemIcon.draw(canvas, item, retângulo).


static func draw(ci: CanvasItem, item: ItemData, r: Rect2) -> void:
	var c := r.get_center()
	var s := minf(r.size.x, r.size.y) * 0.5
	var col := item.color
	var dark := col.darkened(0.45)
	match item.icon:
		ItemData.Icon.SWORD:
			ci.draw_line(c + Vector2(-0.6, 0.6) * s, c + Vector2(0.6, -0.6) * s, col, s * 0.2)
			ci.draw_line(c + Vector2(-0.55, 0.15) * s, c + Vector2(-0.15, 0.55) * s, dark, s * 0.18)
			ci.draw_line(c + Vector2(-0.75, 0.75) * s, c + Vector2(-0.5, 0.5) * s, Color(0.5, 0.33, 0.2), s * 0.18)
		ItemData.Icon.HELMET:
			ci.draw_circle(c + Vector2(0, 0.1) * s, s * 0.6, col)
			ci.draw_rect(Rect2(c + Vector2(-0.65, 0.1) * s, Vector2(1.3, 0.2) * s), dark)
			ci.draw_rect(Rect2(c + Vector2(-0.12, 0.1) * s, Vector2(0.24, 0.55) * s), dark)
		ItemData.Icon.HOOD:
			ci.draw_colored_polygon(PackedVector2Array([c + Vector2(0, -0.75) * s, c + Vector2(0.65, 0.6) * s,
				c + Vector2(-0.65, 0.6) * s]), col)
			ci.draw_circle(c + Vector2(0, 0.2) * s, s * 0.3, dark)
		ItemData.Icon.ARMOR:
			ci.draw_colored_polygon(PackedVector2Array([c + Vector2(-0.7, -0.55) * s, c + Vector2(-0.25, -0.7) * s,
				c + Vector2(0.25, -0.7) * s, c + Vector2(0.7, -0.55) * s, c + Vector2(0.5, 0.0) * s,
				c + Vector2(0.45, 0.7) * s, c + Vector2(-0.45, 0.7) * s, c + Vector2(-0.5, 0.0) * s]), col)
			ci.draw_line(c + Vector2(0, -0.6) * s, c + Vector2(0, 0.65) * s, dark, 2.0)
		ItemData.Icon.RING:
			ci.draw_arc(c + Vector2(0, 0.15) * s, s * 0.45, 0, TAU, 24, col, s * 0.18)
			ci.draw_circle(c + Vector2(0, -0.35) * s, s * 0.2, Color(0.6, 0.95, 1.0))
		ItemData.Icon.AMULET:
			ci.draw_arc(c + Vector2(0, -0.25) * s, s * 0.5, PI * 0.15, PI * 0.85, 16, Color(0.8, 0.7, 0.4), 2.0)
			ci.draw_colored_polygon(PackedVector2Array([c + Vector2(0, 0.0) * s, c + Vector2(0.3, 0.35) * s,
				c + Vector2(0, 0.75) * s, c + Vector2(-0.3, 0.35) * s]), col)
		ItemData.Icon.POTION:
			ci.draw_circle(c + Vector2(0, 0.25) * s, s * 0.5, col)
			ci.draw_rect(Rect2(c + Vector2(-0.15, -0.65) * s, Vector2(0.3, 0.5) * s), Color(0.8, 0.85, 0.9))
			ci.draw_rect(Rect2(c + Vector2(-0.2, -0.75) * s, Vector2(0.4, 0.15) * s), Color(0.55, 0.4, 0.25))
			ci.draw_circle(c + Vector2(-0.18, 0.1) * s, s * 0.1, Color(1, 1, 1, 0.6))
		ItemData.Icon.ORE:
			ci.draw_colored_polygon(PackedVector2Array([c + Vector2(-0.6, 0.3) * s, c + Vector2(-0.3, -0.5) * s,
				c + Vector2(0.4, -0.45) * s, c + Vector2(0.65, 0.25) * s, c + Vector2(0.1, 0.6) * s]), Color(0.45, 0.42, 0.45))
			ci.draw_circle(c + Vector2(-0.1, -0.05) * s, s * 0.15, col)
			ci.draw_circle(c + Vector2(0.25, 0.2) * s, s * 0.12, col)
		ItemData.Icon.HERB:
			ci.draw_line(c + Vector2(0, 0.7) * s, c + Vector2(0, -0.3) * s, dark, 2.0)
			for a in [-0.8, 0.8, -0.4]:
				ci.draw_circle(c + Vector2(a * 0.4, -0.2 + absf(a) * 0.3) * s, s * 0.28, col)
		ItemData.Icon.LEATHER:
			ci.draw_colored_polygon(PackedVector2Array([c + Vector2(-0.65, -0.4) * s, c + Vector2(0.0, -0.6) * s,
				c + Vector2(0.65, -0.4) * s, c + Vector2(0.55, 0.5) * s, c + Vector2(0.0, 0.65) * s,
				c + Vector2(-0.55, 0.5) * s]), col)
		ItemData.Icon.FANG:
			ci.draw_colored_polygon(PackedVector2Array([c + Vector2(-0.35, -0.6) * s, c + Vector2(0.35, -0.6) * s,
				c + Vector2(0.05, 0.75) * s]), col)
		ItemData.Icon.SILK:
			for i in 3:
				ci.draw_arc(c, s * (0.25 + i * 0.2), 0, TAU, 20, col, 2.0)
		ItemData.Icon.SLIME:
			ci.draw_circle(c + Vector2(0, 0.15) * s, s * 0.55, col)
			ci.draw_circle(c + Vector2(-0.2, 0.0) * s, s * 0.1, Color.BLACK)
			ci.draw_circle(c + Vector2(0.2, 0.0) * s, s * 0.1, Color.BLACK)
		ItemData.Icon.LETTER:
			ci.draw_rect(Rect2(c + Vector2(-0.7, -0.45) * s, Vector2(1.4, 0.9) * s), col)
			ci.draw_polyline(PackedVector2Array([c + Vector2(-0.7, -0.45) * s, c + Vector2(0, 0.1) * s,
				c + Vector2(0.7, -0.45) * s]), dark, 2.0)
			ci.draw_circle(c + Vector2(0, 0.1) * s, s * 0.12, Color(0.8, 0.2, 0.2))
