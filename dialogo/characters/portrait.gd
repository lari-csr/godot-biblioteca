@tool
class_name Portrait
extends Control
## Retrato do personagem com expressão. Desenha com formas (ou usa a imagem
## de portraits, se houver). bust = true desenha também o tronco (visual novel).

@export var character: CharacterData:
	set(v):
		character = v
		queue_redraw()
## normal, happy, sad, angry (ou feliz, triste, bravo).
@export var mood: String = "normal":
	set(v):
		mood = CharacterData.mood_id(v)
		_bounce = 1.0
		queue_redraw()
@export var bust: bool = false:
	set(v):
		bust = v
		queue_redraw()
@export var background: Color = Color(0.15, 0.15, 0.22, 1.0)
## Falando: balança um pouco a boca.
var talking: bool = false
## Escurece quem não está falando (visual novel).
var dimmed: bool = false:
	set(v):
		dimmed = v
		modulate = Color(0.55, 0.55, 0.62) if v else Color.WHITE

var _time: float = 0.0
var _bounce: float = 0.0


func _process(delta: float) -> void:
	_time += delta
	_bounce = maxf(0.0, _bounce - delta * 4.0)
	if talking or _bounce > 0.0:
		queue_redraw()


func _draw() -> void:
	if background.a > 0.0 and not bust:
		draw_rect(Rect2(Vector2.ZERO, size), background)
		draw_rect(Rect2(Vector2.ZERO, size), background.lightened(0.3), false, 2.0)
	if not character:
		return
	var tex: Texture2D = character.portraits.get(mood, character.portraits.get("normal"))
	if tex:
		draw_texture_rect(tex, Rect2(Vector2.ZERO, size), false)
		return
	var s := minf(size.x, size.y / (1.6 if bust else 1.0))
	var c := Vector2(size.x / 2.0, (s * 0.5 if bust else size.y * 0.55) - _bounce * s * 0.04)
	draw_face(self, character, mood, c, s * 0.42, talking and fmod(_time, 0.2) < 0.1)
	if bust:
		# Tronco.
		var r := s * 0.42
		var body := PackedVector2Array([c + Vector2(-r * 1.25, r * 3.2), c + Vector2(-r * 1.1, r * 1.45),
			c + Vector2(-r * 0.3, r * 1.05), c + Vector2(r * 0.3, r * 1.05), c + Vector2(r * 1.1, r * 1.45), c + Vector2(r * 1.25, r * 3.2)])
		draw_colored_polygon(body, character.shirt_color)
		draw_rect(Rect2(c + Vector2(-r * 0.22, r * 0.75), Vector2(r * 0.44, r * 0.35)), character.skin_color.darkened(0.1))
		# Redesenha o rosto por cima do pescoço.
		draw_face(self, character, mood, c, r, talking and fmod(_time, 0.2) < 0.1)


## Rosto: centro c, raio r. Pode ser usado por outros nós (balão, mapa).
static func draw_face(ci: CanvasItem, ch: CharacterData, mood_name: String, c: Vector2, r: float, mouth_open: bool = false) -> void:
	var m := CharacterData.mood_id(mood_name)
	var hair := ch.hair_color
	# Cabelo de trás.
	if ch.hair_style == 1:
		ci.draw_rect(Rect2(c + Vector2(-r * 1.05, -r * 0.4), Vector2(r * 2.1, r * 1.7)), hair)
	ci.draw_circle(c, r, ch.skin_color)
	# Cabelo de cima.
	var top := PackedVector2Array()
	for i in 13:
		var a := PI + PI * i / 12.0
		var rr := r * (1.08 + (0.12 if ch.hair_style == 2 and i % 2 == 1 else 0.0))
		top.append(c + Vector2(cos(a), sin(a) * 1.05) * rr)
	top.append(c + Vector2(r * 1.02, -r * 0.15))
	top.append(c + Vector2(-r * 1.02, -r * 0.15))
	ci.draw_colored_polygon(top, hair)
	# Olhos.
	var eye_y := c.y + r * 0.05
	for sx in [-1.0, 1.0]:
		var e := Vector2(c.x + sx * r * 0.38, eye_y)
		if m == "happy":
			ci.draw_arc(e + Vector2(0, r * 0.06), r * 0.13, PI * 1.1, PI * 1.9, 8, Color(0.1, 0.08, 0.08), r * 0.06)
		else:
			ci.draw_circle(e, r * 0.14, Color.WHITE)
			ci.draw_circle(e + Vector2(0, r * 0.02), r * 0.09, ch.eye_color)
			ci.draw_circle(e + Vector2(0, r * 0.02), r * 0.045, Color.BLACK)
		# Sobrancelhas.
		var brow_in := Vector2(c.x + sx * r * 0.18, eye_y - r * 0.25)
		var brow_out := Vector2(c.x + sx * r * 0.56, eye_y - r * 0.25)
		match m:
			"angry":
				brow_in.y += r * 0.1
				brow_out.y -= r * 0.06
			"sad":
				brow_in.y -= r * 0.1
				brow_out.y += r * 0.04
			"happy":
				brow_in.y -= r * 0.05
				brow_out.y -= r * 0.05
		ci.draw_line(brow_in, brow_out, hair.darkened(0.3), r * 0.07)
	# Boca.
	var mc := c + Vector2(0, r * 0.5)
	match m:
		"happy":
			ci.draw_colored_polygon(PackedVector2Array([mc + Vector2(-r * 0.28, -r * 0.05), mc + Vector2(r * 0.28, -r * 0.05),
				mc + Vector2(r * 0.15, r * 0.15), mc + Vector2(-r * 0.15, r * 0.15)]), Color(0.55, 0.15, 0.15))
			ci.draw_circle(c + Vector2(-r * 0.6, r * 0.3), r * 0.12, Color(1, 0.5, 0.5, 0.45))
			ci.draw_circle(c + Vector2(r * 0.6, r * 0.3), r * 0.12, Color(1, 0.5, 0.5, 0.45))
		"sad":
			ci.draw_arc(mc + Vector2(0, r * 0.15), r * 0.2, PI * 1.15, PI * 1.85, 8, Color(0.3, 0.1, 0.1), r * 0.06)
			ci.draw_circle(c + Vector2(-r * 0.4, r * 0.3), r * 0.06, Color(0.5, 0.75, 1))
		"angry":
			ci.draw_line(mc + Vector2(-r * 0.22, r * 0.04), mc + Vector2(r * 0.22, -r * 0.02), Color(0.3, 0.1, 0.1), r * 0.07)
			# Marca de raiva.
			var a := c + Vector2(r * 0.72, -r * 0.7)
			for k in 4:
				var d := Vector2.RIGHT.rotated(PI / 4.0 + k * PI / 2.0)
				ci.draw_line(a + d * r * 0.05, a + d * r * 0.16, Color(0.9, 0.2, 0.2), r * 0.05)
		_:
			ci.draw_line(mc + Vector2(-r * 0.18, 0), mc + Vector2(r * 0.18, 0), Color(0.35, 0.12, 0.12), r * 0.06)
	if mouth_open and m != "happy":
		ci.draw_circle(mc + Vector2(0, r * 0.05), r * 0.09, Color(0.45, 0.12, 0.12))
