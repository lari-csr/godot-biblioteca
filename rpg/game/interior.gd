class_name Interior
extends Node2D
## Um cômodo: piso, paredes com vão da porta embaixo e móveis por tipo.
## Fica numa área separada do mapa; as portas (Door) levam até aqui.

const WALL := 24.0
const DOOR_GAP := 70.0

@export var room: Rect2 = Rect2(0, 0, 500, 340)
## casa, loja, forja, taverna
@export var kind: String = "casa"
@export var title: String = ""
@export var floor_color: Color = Color(0.55, 0.4, 0.28)

## [retângulo (relativo ao canto do cômodo), cor, sólido, desenho]
var furniture: Array = []


func _ready() -> void:
	z_index = -10
	furniture = _furniture_for(kind)
	var body := StaticBody2D.new()
	body.collision_layer = 1
	add_child(body)
	var r := room
	_box(body, Rect2(r.position.x, r.position.y, r.size.x, WALL))
	_box(body, Rect2(r.position.x, r.position.y, WALL, r.size.y))
	_box(body, Rect2(r.end.x - WALL, r.position.y, WALL, r.size.y))
	var half := (r.size.x - DOOR_GAP) / 2.0
	_box(body, Rect2(r.position.x, r.end.y - WALL, half, WALL))
	_box(body, Rect2(r.end.x - half, r.end.y - WALL, half, WALL))
	# fecha o vão da porta logo abaixo (o jogador sai pela Door antes)
	_box(body, Rect2(r.get_center().x - DOOR_GAP / 2.0, r.end.y + 10, DOOR_GAP, 10))
	for f: Array in furniture:
		if f[2]:
			_box(body, Rect2(r.position + (f[0] as Rect2).position, (f[0] as Rect2).size))


## Ponto logo depois de entrar (acima da porta).
func entry_point() -> Vector2:
	return Vector2(room.get_center().x, room.end.y - 50)


## Onde fica a porta de saída.
func exit_point() -> Vector2:
	return Vector2(room.get_center().x, room.end.y - 4)


func _furniture_for(k: String) -> Array:
	var wood := Color(0.45, 0.28, 0.15)
	match k:
		"casa":
			return [[Rect2(30, 40, 90, 140), Color(0.75, 0.25, 0.3), true, "bed"],
				[Rect2(300, 120, 90, 60), wood, true, "table"],
				[Rect2(170, 190, 140, 90), Color(0.3, 0.45, 0.6), false, "rug"]]
		"loja":
			return [[Rect2(40, 30, 560, 40), wood, true, "shelf"],
				[Rect2(170, 140, 300, 40), Color(0.6, 0.4, 0.22), true, "counter"],
				[Rect2(40, 260, 50, 50), Color(0.5, 0.33, 0.2), true, "barrel"],
				[Rect2(100, 260, 50, 50), Color(0.5, 0.33, 0.2), true, "barrel"]]
		"forja":
			return [[Rect2(40, 30, 140, 90), Color(0.35, 0.32, 0.32), true, "furnace"],
				[Rect2(260, 160, 70, 40), Color(0.45, 0.47, 0.52), true, "anvil"],
				[Rect2(450, 30, 150, 30), wood, true, "rack"]]
		"taverna":
			return [[Rect2(40, 60, 260, 40), Color(0.5, 0.3, 0.18), true, "counter"],
				[Rect2(350, 150, 80, 80), wood, true, "round"],
				[Rect2(520, 150, 80, 80), wood, true, "round"],
				[Rect2(430, 290, 80, 80), wood, true, "round"],
				[Rect2(40, 330, 50, 50), Color(0.5, 0.33, 0.2), true, "barrel"],
				[Rect2(100, 330, 50, 50), Color(0.5, 0.33, 0.2), true, "barrel"]]
	# casas de NPC
	return [[Rect2(30, 40, 80, 130), Color(0.3, 0.55, 0.4), true, "bed"],
		[Rect2(300, 140, 90, 60), wood, true, "table"],
		[Rect2(360, 30, 100, 30), wood, true, "shelf"]]


func _box(body: StaticBody2D, r: Rect2) -> void:
	var s := CollisionShape2D.new()
	var rs := RectangleShape2D.new()
	rs.size = r.size
	s.shape = rs
	s.position = r.get_center()
	body.add_child(s)


func _draw() -> void:
	var r := room
	# piso de tábuas
	draw_rect(r, floor_color)
	var y := r.position.y
	while y < r.end.y:
		draw_line(Vector2(r.position.x, y), Vector2(r.end.x, y), floor_color.darkened(0.15), 2.0)
		y += 28.0
	# paredes
	var wall := Color(0.32, 0.25, 0.22)
	draw_rect(Rect2(r.position, Vector2(r.size.x, WALL * 2.0)), wall.lightened(0.15))
	draw_rect(Rect2(r.position, Vector2(r.size.x, WALL)), wall)
	draw_rect(Rect2(r.position, Vector2(WALL, r.size.y)), wall)
	draw_rect(Rect2(r.end.x - WALL, r.position.y, WALL, r.size.y), wall)
	var half := (r.size.x - DOOR_GAP) / 2.0
	draw_rect(Rect2(r.position.x, r.end.y - WALL, half, WALL), wall)
	draw_rect(Rect2(r.end.x - half, r.end.y - WALL, half, WALL), wall)
	# móveis
	for f: Array in furniture:
		var fr := Rect2(r.position + (f[0] as Rect2).position, (f[0] as Rect2).size)
		_draw_piece(fr, f[1], f[3])
	if title != "":
		var font := ThemeDB.fallback_font
		draw_string(font, Vector2(r.position.x, r.position.y + 18), title, HORIZONTAL_ALIGNMENT_CENTER, r.size.x, 16, Color(1, 1, 1, 0.7))


func _draw_piece(fr: Rect2, col: Color, kind_of: String) -> void:
	match kind_of:
		"bed":
			draw_rect(fr, Color(0.85, 0.85, 0.8))
			draw_rect(Rect2(fr.position + Vector2(0, fr.size.y * 0.3), fr.size * Vector2(1, 0.7)), col)
			draw_rect(Rect2(fr.position + Vector2(10, 8), Vector2(fr.size.x - 20, 24)), Color(0.95, 0.95, 0.95))
		"rug":
			draw_rect(fr, col)
			draw_rect(fr.grow(-8), col.lightened(0.2), false, 3.0)
		"shelf", "rack":
			draw_rect(fr, col)
			var x := fr.position.x + 10
			var colors := [Color(0.9, 0.2, 0.25), Color(0.25, 0.45, 0.95), Color(0.4, 0.85, 0.5), Color(1, 0.55, 0.2)]
			var i := 0
			while x < fr.end.x - 10:
				if kind_of == "shelf":
					draw_circle(Vector2(x, fr.get_center().y), 6, colors[i % 4])
				else:
					draw_line(Vector2(x, fr.end.y), Vector2(x, fr.position.y - 10), Color(0.8, 0.82, 0.85), 3.0)
				x += 24
				i += 1
		"counter":
			draw_rect(fr, col)
			draw_rect(Rect2(fr.position, Vector2(fr.size.x, 8)), col.lightened(0.2))
		"barrel":
			draw_circle(fr.get_center(), fr.size.x / 2.0, col)
			draw_arc(fr.get_center(), fr.size.x / 2.0 - 5, 0, TAU, 20, col.darkened(0.3), 3.0)
		"round":
			draw_circle(fr.get_center(), fr.size.x / 2.0, col)
			draw_circle(fr.get_center() + Vector2(-8, -6), 6, Color(0.95, 0.85, 0.5))
		"furnace":
			draw_rect(fr, col)
			var glow := 0.75 + sin(Time.get_ticks_msec() / 200.0) * 0.1
			draw_rect(Rect2(fr.position + Vector2(30, 40), Vector2(80, 40)), Color(1.0, 0.5 * glow, 0.1))
		"anvil":
			draw_rect(fr, col)
			draw_rect(Rect2(fr.position + Vector2(15, fr.size.y), Vector2(40, 14)), col.darkened(0.3))
		_:
			draw_rect(fr, col)
			draw_rect(fr, col.darkened(0.3), false, 2.0)
