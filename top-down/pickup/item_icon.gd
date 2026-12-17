@tool
class_name ItemIcon
extends Node2D
## Desenha o ícone de um ItemData com formas simples (moeda, coração, chave).

@export var item: ItemData:
	set(value):
		item = value
		queue_redraw()


func _draw() -> void:
	if not item:
		return
	draw_icon(self, item.kind, item.color)


## Também usado pelo HUD (qualquer CanvasItem serve).
static func draw_icon(ci: CanvasItem, kind: ItemData.Kind, color: Color, at: Vector2 = Vector2.ZERO) -> void:
	var dark := color.darkened(0.45)
	match kind:
		ItemData.Kind.COIN:
			ci.draw_circle(at, 4.5, dark)
			ci.draw_circle(at, 3.5, color)
			ci.draw_rect(Rect2(at + Vector2(-0.5, -2), Vector2(1, 4)), dark)
		ItemData.Kind.HEART:
			ci.draw_colored_polygon(heart_points(at, 1.0), dark)
			ci.draw_colored_polygon(heart_points(at, 0.75), color)
		ItemData.Kind.KEY:
			ci.draw_circle(at + Vector2(-3, 0), 3.0, dark)
			ci.draw_circle(at + Vector2(-3, 0), 1.2, Color(0, 0, 0, 0.6))
			ci.draw_rect(Rect2(at + Vector2(-0.5, -1), Vector2(6, 2)), dark)
			ci.draw_rect(Rect2(at + Vector2(3.5, 1), Vector2(1, 2)), dark)
			ci.draw_rect(Rect2(at + Vector2(1.5, 1), Vector2(1, 1.5)), dark)
			ci.draw_rect(Rect2(at + Vector2(-0.5, -0.5), Vector2(5.5, 1)), color)


## Coração com ~10 px de largura (escala 1).
static func heart_points(at: Vector2, s: float) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for p: Vector2 in [Vector2(0, 4.5), Vector2(-4.5, 0), Vector2(-5, -2), Vector2(-4, -4), Vector2(-2, -4.5),
			Vector2(0, -3), Vector2(2, -4.5), Vector2(4, -4), Vector2(5, -2), Vector2(4.5, 0)]:
		pts.append(at + p * s)
	return pts
