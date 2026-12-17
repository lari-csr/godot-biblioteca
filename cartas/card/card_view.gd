class_name CardView
extends Node2D
## Uma carta na tela. Origem no centro. Quem move é a mão (target_*);
## a carta só desliza até lá, vira, brilha e inclina.

signal flipped(face_up: bool)

const SIZE := Vector2(140, 196)

@export var data: CardData:
	set(v):
		data = v
		if is_node_ready():
			refresh()
@export var face_up: bool = true:
	set(v):
		face_up = v
		if is_node_ready():
			refresh()
## Escurece quando não dá para jogar.
@export var playable: bool = true:
	set(v):
		playable = v
		modulate = Color.WHITE if v else Color(0.55, 0.55, 0.6)
## Brilho em volta (cartas jogáveis).
@export var glow: bool = false
## Velocidade com que desliza até o alvo.
@export var follow_speed: float = 14.0
## Quanto inclina por velocidade ao ser arrastada.
@export var tilt_amount: float = 0.0012
@export var back_color: Color = Color(0.2, 0.22, 0.4)

## Para onde a carta desliza. follow = false: ninguém move sozinho.
var target_position: Vector2
var target_rotation: float = 0.0
var target_scale: Vector2 = Vector2.ONE
var follow: bool = true
var hovered: bool = false
var dragging: bool = false
## Atributo destacado (demo de comparar). -1 = nenhum.
var selected_stat: int = -1:
	set(v):
		selected_stat = v
		queue_redraw()
## Atributo com o mouse em cima.
var hover_stat: int = -1:
	set(v):
		if hover_stat != v:
			hover_stat = v
			queue_redraw()

var _base_scale: Vector2 = Vector2.ONE
var _base_rot: float = 0.0
var _flip: float = 1.0
var _shake: float = 0.0
var _time: float = 0.0
var _last_pos: Vector2
var _tilt: float = 0.0

@onready var _name: FitLabel = $Name
@onready var _cost: Label = $Cost
@onready var _type: Label = $Type
@onready var _text: FitLabel = $Text


func _ready() -> void:
	target_position = position
	_last_pos = position
	_base_scale = scale
	target_scale = scale
	refresh()


## Coloca na hora, sem deslizar.
func snap(pos: Vector2, rot: float = 0.0, s: Vector2 = Vector2.ONE) -> void:
	position = pos
	target_position = pos
	_base_rot = rot
	target_rotation = rot
	_base_scale = s
	target_scale = s
	_last_pos = pos
	_apply()


func refresh() -> void:
	var front := face_up and data != null
	for l: Control in [_name, _cost, _type, _text]:
		l.visible = front
	if front:
		_name.set_fit_text(data.display_name)
		_cost.text = str(data.cost)
		_cost.visible = data.type != CardData.Type.CREATURE
		_type.text = data.type_name()
		_text.visible = data.stats.is_empty()
		_text.set_fit_text(data.text())
	queue_redraw()


## Vira com animação. to_face_up: lado que fica para cima.
func flip(to_face_up: bool = not face_up, duration: float = 0.25) -> void:
	var tw := create_tween()
	tw.tween_property(self, "_flip", 0.0, duration / 2.0).set_ease(Tween.EASE_IN)
	tw.tween_callback(func() -> void:
		face_up = to_face_up
		flipped.emit(to_face_up))
	tw.tween_property(self, "_flip", 1.0, duration / 2.0).set_ease(Tween.EASE_OUT)


## Treme (ex.: tentou jogar sem energia).
func shake() -> void:
	_shake = 1.0


func contains(global_point: Vector2) -> bool:
	return Rect2(-SIZE / 2.0, SIZE).has_point(to_local(global_point))


## Retângulo (local) da linha de atributo i.
func stat_rect(i: int) -> Rect2:
	return Rect2(-64, 20 + i * 18, 128, 17)


## Atributo no ponto (global), ou -1.
func stat_at(global_point: Vector2) -> int:
	if not data or not face_up:
		return -1
	var local := to_local(global_point)
	for i in data.stats.size():
		if stat_rect(i).has_point(local):
			return i
	return -1


func _process(delta: float) -> void:
	_time += delta
	var k := 1.0 - exp(-follow_speed * delta)
	if follow and not dragging:
		position = position.lerp(target_position, k)
	_base_scale = _base_scale.lerp(target_scale, k)
	# Inclina conforme a velocidade ao arrastar.
	var vel := (position - _last_pos) / maxf(delta, 0.001)
	_last_pos = position
	var tilt_target := clampf(vel.x * tilt_amount, -0.4, 0.4) if dragging else 0.0
	_tilt = lerpf(_tilt, tilt_target, 1.0 - exp(-12.0 * delta))
	_base_rot = lerp_angle(_base_rot, 0.0 if dragging else target_rotation, k)
	_shake = maxf(0.0, _shake - delta * 3.0)
	_apply()
	if glow or _shake > 0.0:
		queue_redraw()


func _apply() -> void:
	rotation = _base_rot + _tilt + sin(_time * 60.0) * 0.08 * _shake
	scale = _base_scale * Vector2(maxf(absf(_flip), 0.01), 1.0)


func _draw() -> void:
	var r := Rect2(-SIZE / 2.0, SIZE)
	if glow and face_up:
		var a := 0.45 + 0.25 * sin(_time * 5.0)
		_round(r.grow(7), Color(1, 0.85, 0.3, a * 0.4), 12)
		_round(r.grow(3), Color(1, 0.9, 0.4, a), 10)
	_round(r.grow(1), Color(0, 0, 0, 0.6), 9)
	if not face_up or not data:
		_draw_back(r)
		return
	var tc := data.type_color()
	_round(r, tc.darkened(0.3), 8)
	_round(r.grow(-4), Color(0.93, 0.9, 0.82), 6)
	# Arte.
	var art := Rect2(-62, -72, 124, 76)
	draw_rect(art.grow(2), tc.darkened(0.4))
	draw_rect(art, data.art_color.darkened(0.55))
	if data.art:
		draw_texture_rect(data.art, art, false)
	else:
		CardArt.draw(self, data.art_icon, art, data.art_color)
	# Faixa do nome.
	_round(Rect2(-64, -96, 128, 22), tc, 5)
	# Custo.
	if data.type != CardData.Type.CREATURE:
		draw_circle(Vector2(-58, -86), 15, Color(0.1, 0.1, 0.15))
		draw_circle(Vector2(-58, -86), 13, Color(0.3, 0.75, 0.95))
	# Atributos (demo de comparar).
	var font := ThemeDB.fallback_font
	var i := 0
	for key in data.stats:
		var sr := stat_rect(i)
		if i == selected_stat:
			draw_rect(sr, Color(1, 0.8, 0.2, 0.8))
		elif i == hover_stat:
			draw_rect(sr, Color(1, 0.9, 0.5, 0.4))
		elif i % 2 == 0:
			draw_rect(sr, Color(0, 0, 0, 0.06))
		draw_string(font, sr.position + Vector2(4, 13), key, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color(0.15, 0.12, 0.1))
		draw_string(font, sr.position + Vector2(0, 13), str(data.stats[key]), HORIZONTAL_ALIGNMENT_RIGHT, sr.size.x - 4, 13, Color(0.15, 0.12, 0.1))
		i += 1


func _draw_back(r: Rect2) -> void:
	_round(r, back_color.darkened(0.3), 8)
	_round(r.grow(-6), back_color, 6)
	# Losangos.
	for y in range(-80, 90, 20):
		for x in range(-50, 60, 20):
			var c := Vector2(x + (10 if (y / 20) % 2 == 0 else 0), y)
			draw_colored_polygon(PackedVector2Array([c + Vector2(0, -6), c + Vector2(6, 0), c + Vector2(0, 6), c + Vector2(-6, 0)]), back_color.lightened(0.15))
	draw_circle(Vector2.ZERO, 26, back_color.darkened(0.2))
	CardArt.draw(self, CardArt.Icon.STAR, Rect2(-24, -24, 48, 48), Color(1, 0.85, 0.3))


func _round(r: Rect2, color: Color, radius: int) -> void:
	var sb := StyleBoxFlat.new()
	sb.bg_color = color
	sb.set_corner_radius_all(radius)
	draw_style_box(sb, r)
