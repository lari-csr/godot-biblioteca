@tool
class_name Hotspot
extends Polygon2D
## Área clicável de formato livre: desenhe o polígono com a ferramenta do editor.
## O que acontece vem de data (ObjectData). O desenho do objeto pode ficar
## nos filhos: eles somem junto quando o hotspot some (show_if / hide_if).

@export var data: ObjectData
## Só aparece se esta variável estiver ligada (vazio = sempre).
@export var show_if: String = ""
## Some se esta variável estiver ligada (ex.: "pegou_chave").
@export var hide_if: String = ""
## Onde o personagem para (relativo ao hotspot). Zero = embaixo do polígono.
@export var walk_point: Vector2 = Vector2.ZERO
@export var outline_color: Color = Color(1, 0.95, 0.6)

var hovered: bool = false:
	set(v):
		if hovered != v:
			hovered = v
			queue_redraw()
var show_debug: bool = false:
	set(v):
		show_debug = v
		queue_redraw()


func _ready() -> void:
	# A área é invisível no jogo (o desenho fica nos filhos).
	color = Color(1, 0.85, 0.2, 0.3) if Engine.is_editor_hint() else Color(0, 0, 0, 0)


func display_name() -> String:
	return data.display_name if data else name


## Polígono em coordenadas globais.
func global_polygon() -> PackedVector2Array:
	var out := PackedVector2Array()
	for p in polygon:
		out.append(to_global(p))
	return out


func contains(global_point: Vector2) -> bool:
	return is_visible_in_tree() and polygon.size() >= 3 \
		and Geometry2D.is_point_in_polygon(to_local(global_point), polygon)


func center() -> Vector2:
	var c := Vector2.ZERO
	for p in polygon:
		c += p
	return to_global(c / maxf(polygon.size(), 1))


## Onde o personagem deve parar para usar o objeto.
func walk_target() -> Vector2:
	if walk_point != Vector2.ZERO:
		return to_global(walk_point)
	var r := Rect2(polygon[0], Vector2.ZERO)
	for p in polygon:
		r = r.expand(p)
	return to_global(Vector2(r.get_center().x, r.end.y + 6.0))


## Mostra ou esconde conforme as variáveis.
func refresh(flags: Dictionary) -> void:
	visible = (show_if == "" or flags.has(show_if)) and (hide_if == "" or not flags.has(hide_if))
	if not visible:
		hovered = false


func _draw() -> void:
	if Engine.is_editor_hint() or polygon.size() < 3:
		return
	var loop := polygon + PackedVector2Array([polygon[0]])
	if show_debug:
		draw_colored_polygon(polygon, Color(1, 0.3, 0.9, 0.25))
		draw_polyline(loop, Color(1, 0.4, 1), 1.0)
		var font := ThemeDB.fallback_font
		draw_string_outline(font, polygon[0] + Vector2(2, 10), display_name(), HORIZONTAL_ALIGNMENT_LEFT, -1, 8, 3, Color.BLACK)
		draw_string(font, polygon[0] + Vector2(2, 10), display_name(), HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color(1, 0.7, 1))
	if hovered:
		# Contorno com sombra, para aparecer em fundo claro e escuro.
		draw_polyline(loop, Color(0, 0, 0, 0.6), 3.0)
		draw_polyline(loop, outline_color, 1.5)
