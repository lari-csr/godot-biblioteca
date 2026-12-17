@tool
class_name HiddenTarget
extends Node2D
## Um objeto para achar. Os lugares possíveis são Marker2D filhos: no começo
## da partida o jogo sorteia um deles. Sem Marker2D, fica onde está.

@export var item: ItemData:
	set(v):
		item = v
		queue_redraw()
@export var size: float = 26.0:
	set(v):
		size = v
		queue_redraw()
## Giro máximo sorteado (graus), para variar mais.
@export var random_rotation: float = 20.0
## Raio mínimo de clique (objetos finos ficam fáceis de acertar).
@export var min_hit_radius: float = 8.0

var found: bool = false
var show_debug: bool = false:
	set(v):
		show_debug = v
		queue_redraw()
var glow: float = 0.0:
	set(v):
		glow = v
		queue_redraw()


## Lugares possíveis, em coordenadas globais.
func spots() -> Array[Vector2]:
	var out: Array[Vector2] = []
	for c in get_children():
		if c is Marker2D:
			out.append((c as Marker2D).global_position)
	return out


## Vai para um dos lugares (rng decide).
func place_random(rng: RandomNumberGenerator) -> void:
	var list := spots()
	if not list.is_empty():
		var p := list[rng.randi_range(0, list.size() - 1)]
		global_position = p
		# Os marcadores andaram junto: devolve eles para onde estavam.
		var i := 0
		for c in get_children():
			if c is Marker2D:
				(c as Marker2D).global_position = list[i]
				i += 1
	rotation = deg_to_rad(rng.randf_range(-random_rotation, random_rotation))


func hit(global_point: Vector2) -> bool:
	if found or not visible:
		return false
	var local := to_local(global_point)
	return local.length() <= min_hit_radius or ItemIcon.hit(item, local, size)


func _draw() -> void:
	if glow > 0.0:
		draw_circle(Vector2.ZERO, size * (0.75 + 0.25 * glow), Color(1, 0.95, 0.4, 0.45 * glow))
		draw_arc(Vector2.ZERO, size * (0.8 + 0.3 * glow), 0, TAU, 24, Color(1, 1, 0.6, glow), 2.0)
	ItemIcon.draw_item(self, item, Vector2.ZERO, size)
	if show_debug or Engine.is_editor_hint():
		draw_arc(Vector2.ZERO, size * 0.6, 0, TAU, 20, Color(1, 0.4, 1), 1.0)
		if item and not Engine.is_editor_hint():
			var font := ThemeDB.fallback_font
			draw_string_outline(font, Vector2(-size / 2.0, -size * 0.65), item.display_name, HORIZONTAL_ALIGNMENT_LEFT, -1, 8, 3, Color.BLACK)
			draw_string(font, Vector2(-size / 2.0, -size * 0.65), item.display_name, HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color(1, 0.7, 1))
		# Lugares possíveis.
		for s in spots():
			var l := to_local(s)
			draw_line(l + Vector2(-4, 0), l + Vector2(4, 0), Color(1, 0.4, 1, 0.7), 1.0)
			draw_line(l + Vector2(0, -4), l + Vector2(0, 4), Color(1, 0.4, 1, 0.7), 1.0)
