class_name PersonDrawer
## Desenha uma pessoa vista de cima com formas simples (jogador e NPCs).


static func draw(ci: CanvasItem, skin: Color, hair: Color, shirt: Color, facing: Vector2,
		hat: Color = Color(0, 0, 0, 0), bob: float = 0.0) -> void:
	ci.draw_circle(Vector2(0, 14), 13.0, Color(0, 0, 0, 0.25))
	var b := Vector2(0, bob)
	# corpo
	ci.draw_circle(b + Vector2(0, 4), 13.0, shirt)
	ci.draw_circle(b + Vector2(0, 4), 13.0, shirt.darkened(0.3), false, 2.0)
	# cabeça
	var h := b + Vector2(0, -10)
	ci.draw_circle(h, 10.0, skin)
	if hat.a > 0.0:
		ci.draw_circle(h + Vector2(0, -3), 10.5, hat)
		ci.draw_rect(Rect2(h + Vector2(-11, -2), Vector2(22, 3)), hat.darkened(0.3))
	else:
		ci.draw_circle(h + Vector2(0, -4), 9.0, hair)
	# olhos para onde olha
	var f := facing.normalized() if facing.length() > 0.1 else Vector2.DOWN
	if f.y > -0.5:
		var side := Vector2(f.y, -f.x) * 0.0 + Vector2(f.x * 3.0, 0)
		ci.draw_circle(h + Vector2(-3.5, 2) + side, 1.6, Color.BLACK)
		ci.draw_circle(h + Vector2(3.5, 2) + side, 1.6, Color.BLACK)
