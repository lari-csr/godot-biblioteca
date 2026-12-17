class_name CardArt
extends RefCounted
## Desenha a arte da carta com formas simples (quando não há imagem).

enum Icon { SWORD, SHIELD, HEART, CARDS, BOLT, FIRE, SKULL, STAR, CLAW, POTION, EYE, WAVE, LEAF, MOON, CROWN, BEAST }


## Desenha o ícone dentro de rect, no CanvasItem ci.
static func draw(ci: CanvasItem, icon: Icon, rect: Rect2, color: Color) -> void:
	var c := rect.get_center()
	var s := minf(rect.size.x, rect.size.y) * 0.42
	var light := color.lightened(0.35)
	var dark := color.darkened(0.45)
	match icon:
		Icon.SWORD:
			_poly(ci, c, s, [Vector2(-0.1, -1), Vector2(0.1, -1), Vector2(0.1, 0.4), Vector2(-0.1, 0.4)], light)
			_poly(ci, c, s, [Vector2(-0.45, 0.4), Vector2(0.45, 0.4), Vector2(0.45, 0.52), Vector2(-0.45, 0.52)], dark)
			_poly(ci, c, s, [Vector2(-0.08, 0.52), Vector2(0.08, 0.52), Vector2(0.08, 0.95), Vector2(-0.08, 0.95)], color)
		Icon.SHIELD:
			_poly(ci, c, s, [Vector2(-0.75, -0.8), Vector2(0.75, -0.8), Vector2(0.7, 0.1), Vector2(0, 0.95), Vector2(-0.7, 0.1)], color)
			_poly(ci, c, s, [Vector2(-0.5, -0.6), Vector2(0.5, -0.6), Vector2(0.46, 0.05), Vector2(0, 0.65), Vector2(-0.46, 0.05)], light)
		Icon.HEART:
			ci.draw_circle(c + Vector2(-0.38, -0.25) * s, 0.42 * s, color)
			ci.draw_circle(c + Vector2(0.38, -0.25) * s, 0.42 * s, color)
			_poly(ci, c, s, [Vector2(-0.78, -0.1), Vector2(0.78, -0.1), Vector2(0, 0.85)], color)
			ci.draw_circle(c + Vector2(-0.45, -0.35) * s, 0.12 * s, light)
		Icon.CARDS:
			for i in 3:
				var o := Vector2(-0.35 + i * 0.3, -0.1 + absf(i - 1) * 0.1)
				_poly(ci, c, s, _rot_rect(o, Vector2(0.5, 0.75), (i - 1) * 0.3), dark if i % 2 == 0 else light)
		Icon.BOLT:
			_poly(ci, c, s, [Vector2(0.15, -1), Vector2(-0.5, 0.1), Vector2(-0.05, 0.1), Vector2(-0.2, 1), Vector2(0.5, -0.15), Vector2(0.05, -0.15)], Color(1, 0.9, 0.3))
		Icon.FIRE:
			_poly(ci, c, s, [Vector2(0, -1), Vector2(0.35, -0.4), Vector2(0.6, -0.6), Vector2(0.7, 0.2), Vector2(0.4, 0.8), Vector2(-0.4, 0.8), Vector2(-0.7, 0.2), Vector2(-0.45, -0.35), Vector2(-0.2, -0.2)], Color(1, 0.45, 0.1))
			_poly(ci, c, s, [Vector2(0, -0.3), Vector2(0.35, 0.3), Vector2(0.2, 0.75), Vector2(-0.2, 0.75), Vector2(-0.35, 0.3)], Color(1, 0.85, 0.3))
		Icon.SKULL:
			ci.draw_circle(c + Vector2(0, -0.15) * s, 0.65 * s, Color(0.92, 0.9, 0.85))
			_poly(ci, c, s, [Vector2(-0.35, 0.3), Vector2(0.35, 0.3), Vector2(0.3, 0.75), Vector2(-0.3, 0.75)], Color(0.92, 0.9, 0.85))
			ci.draw_circle(c + Vector2(-0.25, -0.15) * s, 0.16 * s, dark)
			ci.draw_circle(c + Vector2(0.25, -0.15) * s, 0.16 * s, dark)
		Icon.STAR:
			var pts: Array = []
			for i in 10:
				var r := 1.0 if i % 2 == 0 else 0.42
				var a := -PI / 2 + TAU * i / 10.0
				pts.append(Vector2(cos(a), sin(a)) * r * 0.95)
			_poly(ci, c, s, pts, Color(1, 0.85, 0.3))
		Icon.CLAW:
			for i in 3:
				var x := -0.45 + i * 0.45
				_poly(ci, c, s, [Vector2(x - 0.12, -0.9), Vector2(x + 0.05, -0.9), Vector2(x + 0.3, 0.9), Vector2(x + 0.1, 0.9)], light)
		Icon.POTION:
			_poly(ci, c, s, [Vector2(-0.15, -0.95), Vector2(0.15, -0.95), Vector2(0.15, -0.4), Vector2(-0.15, -0.4)], dark)
			ci.draw_circle(c + Vector2(0, 0.25) * s, 0.65 * s, color)
			ci.draw_circle(c + Vector2(-0.22, 0.05) * s, 0.15 * s, light)
		Icon.EYE:
			var eye: Array = []
			for i in 16:
				var a := TAU * i / 16.0
				eye.append(Vector2(cos(a) * 0.9, sin(a) * 0.45))
			_poly(ci, c, s, eye, Color(0.95, 0.95, 0.9))
			ci.draw_circle(c, 0.35 * s, color)
			ci.draw_circle(c, 0.15 * s, Color.BLACK)
		Icon.WAVE:
			for k in 3:
				var line := PackedVector2Array()
				for i in 13:
					var x := -0.9 + i * 0.15
					line.append(c + Vector2(x, -0.5 + k * 0.45 + sin(x * 5.0) * 0.15) * s)
				ci.draw_polyline(line, light if k % 2 == 0 else color, maxf(2.0, s * 0.12))
		Icon.LEAF:
			_poly(ci, c, s, [Vector2(0, -0.95), Vector2(0.5, -0.4), Vector2(0.55, 0.2), Vector2(0, 0.85), Vector2(-0.55, 0.2), Vector2(-0.5, -0.4)], color)
			ci.draw_line(c + Vector2(0, -0.7) * s, c + Vector2(0, 0.95) * s, dark, maxf(1.5, s * 0.06))
		Icon.MOON:
			ci.draw_circle(c, 0.75 * s, Color(0.95, 0.92, 0.7))
			ci.draw_circle(c + Vector2(0.35, -0.2) * s, 0.65 * s, dark)
		Icon.CROWN:
			_poly(ci, c, s, [Vector2(-0.8, 0.5), Vector2(-0.8, -0.5), Vector2(-0.4, 0), Vector2(0, -0.7), Vector2(0.4, 0), Vector2(0.8, -0.5), Vector2(0.8, 0.5)], Color(1, 0.8, 0.25))
		Icon.BEAST:
			ci.draw_circle(c + Vector2(0, 0.1) * s, 0.6 * s, color)
			_poly(ci, c, s, [Vector2(-0.6, -0.2), Vector2(-0.45, -0.85), Vector2(-0.15, -0.45)], color)
			_poly(ci, c, s, [Vector2(0.6, -0.2), Vector2(0.45, -0.85), Vector2(0.15, -0.45)], color)
			ci.draw_circle(c + Vector2(-0.22, 0.0) * s, 0.09 * s, Color(1, 0.9, 0.3))
			ci.draw_circle(c + Vector2(0.22, 0.0) * s, 0.09 * s, Color(1, 0.9, 0.3))
			_poly(ci, c, s, [Vector2(-0.12, 0.3), Vector2(0.12, 0.3), Vector2(0, 0.42)], dark)


static func _poly(ci: CanvasItem, c: Vector2, s: float, pts: Array, color: Color) -> void:
	var out := PackedVector2Array()
	for p: Vector2 in pts:
		out.append(c + p * s)
	ci.draw_colored_polygon(out, color)


static func _rot_rect(center: Vector2, size: Vector2, angle: float) -> Array:
	var out: Array = []
	for p in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
		out.append(center + (p * size / 2.0).rotated(angle))
	return out
