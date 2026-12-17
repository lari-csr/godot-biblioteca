class_name ItemIcon
extends Node2D
## Desenha o ícone de um ItemData. draw_item() também é usado pela barra,
## pela lista de objetos escondidos (silhueta) e pelo cursor.

@export var item: ItemData:
	set(v):
		item = v
		queue_redraw()
@export var size: float = 24.0
## Desenha tudo numa cor só (silhueta).
@export var silhouette: bool = false
@export var silhouette_color: Color = Color(0.08, 0.08, 0.12)
## Brilho em volta (dica).
var glow: float = 0.0:
	set(v):
		glow = v
		queue_redraw()


func _draw() -> void:
	if glow > 0.0:
		draw_circle(Vector2.ZERO, size * (0.7 + 0.15 * glow), Color(1, 0.95, 0.5, 0.35 * glow))
	draw_item(self, item, Vector2.ZERO, size, silhouette_color if silhouette else Color(0, 0, 0, 0))


## Desenha o item centrado em at, cabendo num quadrado de lado size.
## tint com alfa > 0: desenha tudo nessa cor.
static func draw_item(ci: CanvasItem, it: ItemData, at: Vector2, size: float, tint: Color = Color(0, 0, 0, 0)) -> void:
	if not it:
		return
	if it.icon_texture:
		ci.draw_texture_rect(it.icon_texture, Rect2(at - Vector2.ONE * size / 2.0, Vector2.ONE * size), false,
			tint if tint.a > 0.0 else Color.WHITE)
		return
	var half := size / 2.0
	for i in it.icon_polygons.size():
		var pts := PackedVector2Array()
		for p in it.icon_polygons[i]:
			pts.append(at + p * half)
		if pts.size() < 3:
			continue
		var c := tint if tint.a > 0.0 else it.icon_colors[mini(i, it.icon_colors.size() - 1)]
		ci.draw_colored_polygon(pts, c)
		if tint.a <= 0.0:
			ci.draw_polyline(pts + PackedVector2Array([pts[0]]), c.darkened(0.5), 1.0)


## O ponto (relativo ao centro) está em cima do desenho do item?
static func hit(it: ItemData, local: Vector2, size: float) -> bool:
	if not it or it.icon_texture:
		return Rect2(-Vector2.ONE * size / 2.0, Vector2.ONE * size).has_point(local)
	var p := local / (size / 2.0)
	for poly in it.icon_polygons:
		if poly.size() >= 3 and Geometry2D.is_point_in_polygon(p, poly):
			return true
	return false
