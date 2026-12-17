class_name AdventureCursor
extends Node2D
## Cursor desenhado (esconde o do sistema). Muda conforme o que está embaixo
## (olhar, pegar, usar, falar, sair), mostra o nome do objeto e o item na mão.
## Ponha dentro de um CanvasLayer alto.

enum Mode { POINT, LOOK, TAKE, USE, TALK, EXIT, WAIT }

@export var color: Color = Color(1, 1, 1)
@export var outline: Color = Color(0, 0, 0)
@export var hide_system_cursor: bool = true

var mode: Mode = Mode.POINT:
	set(v):
		if mode != v:
			mode = v
			queue_redraw()
## Nome mostrado ao lado do cursor.
var label: String = "":
	set(v):
		if label != v:
			label = v
			queue_redraw()
## Item na mão (desenhado junto do cursor).
var item: ItemData:
	set(v):
		item = v
		queue_redraw()
## Direção da seta de saída (ex.: Vector2.LEFT).
var exit_dir: Vector2 = Vector2.UP


static func mode_for(verb: ObjectData.Verb) -> Mode:
	return [Mode.LOOK, Mode.TAKE, Mode.USE, Mode.TALK, Mode.EXIT][verb]


func _ready() -> void:
	z_index = 100
	if hide_system_cursor:
		Input.mouse_mode = Input.MOUSE_MODE_HIDDEN


func _exit_tree() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func _process(_delta: float) -> void:
	position = get_viewport().get_mouse_position()
	if mode == Mode.WAIT:
		queue_redraw()


func _draw() -> void:
	if item:
		draw_circle(Vector2(14, 14), 11.0, Color(0, 0, 0, 0.45))
		ItemIcon.draw_item(self, item, Vector2(14, 14), 18.0)
	match mode:
		Mode.POINT:
			_poly([Vector2(0, 0), Vector2(0, 12), Vector2(3, 9), Vector2(6, 14), Vector2(8, 13), Vector2(5, 8), Vector2(9, 8)])
		Mode.LOOK:
			# Olho.
			var pts := PackedVector2Array()
			for i in 16:
				var a := TAU * i / 16.0
				pts.append(Vector2(cos(a) * 8.0, sin(a) * 4.5))
			_poly(pts)
			draw_circle(Vector2.ZERO, 2.6, Color(0.2, 0.4, 0.8))
			draw_circle(Vector2.ZERO, 1.2, Color.BLACK)
		Mode.TAKE:
			# Mão aberta.
			_poly([Vector2(-5, 7), Vector2(-6, 0), Vector2(-5, -5), Vector2(-3, -5), Vector2(-3, -1), Vector2(-2, -8),
				Vector2(0, -8), Vector2(0, -2), Vector2(1, -9), Vector2(3, -9), Vector2(3, -2), Vector2(4, -7),
				Vector2(6, -7), Vector2(6, 2), Vector2(8, -1), Vector2(9, 0), Vector2(5, 7)])
		Mode.USE:
			# Engrenagem.
			var g := PackedVector2Array()
			for i in 16:
				var a := TAU * i / 16.0
				var r := 8.0 if i % 2 == 0 else 5.5
				g.append(Vector2(cos(a), sin(a)) * r)
			_poly(g)
			draw_circle(Vector2.ZERO, 2.2, outline)
		Mode.TALK:
			# Balão de fala.
			_poly([Vector2(-8, -7), Vector2(8, -7), Vector2(8, 3), Vector2(0, 3), Vector2(-5, 8), Vector2(-4, 3), Vector2(-8, 3)])
			for x: float in [-4.0, 0.0, 4.0]:
				draw_circle(Vector2(x, -2), 1.1, outline)
		Mode.EXIT:
			# Seta na direção da saída.
			var arrow := PackedVector2Array([Vector2(0, -9), Vector2(8, 0), Vector2(3, 0), Vector2(3, 8), Vector2(-3, 8), Vector2(-3, 0), Vector2(-8, 0)])
			var rot := exit_dir.angle() + PI / 2.0
			for i in arrow.size():
				arrow[i] = arrow[i].rotated(rot)
			_poly(arrow)
		Mode.WAIT:
			var t := Time.get_ticks_msec() / 1000.0
			draw_arc(Vector2.ZERO, 6.0, t * 6.0, t * 6.0 + 4.0, 12, outline, 4.0)
			draw_arc(Vector2.ZERO, 6.0, t * 6.0, t * 6.0 + 4.0, 12, color, 2.0)
	if label != "":
		var font := ThemeDB.fallback_font
		var w := font.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, 8).x
		# Fica do lado esquerdo perto da borda direita, para não sair da tela.
		var x := 12.0 if position.x + w + 16.0 < get_viewport_rect().size.x else -w - 12.0
		var at := Vector2(x, -10)
		draw_string_outline(font, at, label, HORIZONTAL_ALIGNMENT_LEFT, -1, 8, 4, Color(0, 0, 0, 0.85))
		draw_string(font, at, label, HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color(1, 0.95, 0.7))


func _poly(points: Array) -> void:
	var pts := PackedVector2Array(points)
	draw_polyline(pts + PackedVector2Array([pts[0]]), outline, 3.0)
	draw_colored_polygon(pts, color)
