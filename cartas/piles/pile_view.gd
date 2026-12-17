class_name PileView
extends Node2D
## Desenho de uma pilha: cartas empilhadas, contador e nome.
## Clique (ou confirm com o foco) emite clicked.

signal clicked

@export var title: String = "Baralho"
@export var face_up: bool = false
@export var back_color: Color = Color(0.2, 0.22, 0.4)
@export var card_scale: float = 0.55
## Mostra "Ver" ao passar o mouse (pilhas que dá para abrir).
@export var clickable: bool = false

var pile: CardPile:
	set(v):
		if pile and pile.changed.is_connected(_on_changed):
			pile.changed.disconnect(_on_changed)
		pile = v
		if pile:
			pile.changed.connect(_on_changed)
		queue_redraw()
## Contagem mostrada (pode ficar diferente da pilha durante as animações).
var shown_count: int = -1
var _hover: bool = false
var _bump: float = 0.0


func size() -> Vector2:
	return CardView.SIZE * card_scale


func count() -> int:
	return shown_count if shown_count >= 0 else (pile.count() if pile else 0)


func contains(global_point: Vector2) -> bool:
	return Rect2(-size() / 2.0 - Vector2(4, 4), size() + Vector2(8, 30)).has_point(to_local(global_point))


## Pulinho no contador (carta entrou ou saiu).
func bump() -> void:
	_bump = 1.0


func _on_changed() -> void:
	bump()
	queue_redraw()


func _process(delta: float) -> void:
	var h := clickable and contains(get_global_mouse_position())
	if h != _hover:
		_hover = h
		queue_redraw()
	if _bump > 0.0:
		_bump = maxf(0.0, _bump - delta * 4.0)
		queue_redraw()


func _unhandled_input(event: InputEvent) -> void:
	var mb := event as InputEventMouseButton
	if clickable and mb and mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT and contains(mb.position):
		clicked.emit()
		get_viewport().set_input_as_handled()


func _draw() -> void:
	var s := size()
	var n := count()
	var font := ThemeDB.fallback_font
	var layers := mini(n, 6)
	if n == 0:
		_rounded(Rect2(-s / 2.0, s), Color(1, 1, 1, 0.08), Color(1, 1, 1, 0.25))
	for i in layers:
		var o := Vector2(-i * 1.5, -i * 2.0)
		var r := Rect2(-s / 2.0 + o, s)
		_rounded(r, back_color.darkened(0.3) if face_up else back_color, Color(0, 0, 0, 0.6))
		if i == layers - 1:
			if face_up:
				_rounded(r.grow(-4), Color(0.9, 0.87, 0.8), Color(0, 0, 0, 0))
			else:
				CardArt.draw(self, CardArt.Icon.STAR, Rect2(r.get_center() - Vector2(14, 14), Vector2(28, 28)), Color(1, 0.85, 0.3))
	if _hover:
		_rounded(Rect2(-s / 2.0, s).grow(4), Color(1, 1, 1, 0.12), Color(1, 0.9, 0.4))
	# Contador.
	var c := Vector2(s.x / 2.0 - 4, s.y / 2.0 - 4)
	var rad := 15.0 + 4.0 * _bump
	draw_circle(c, rad + 2, Color(0, 0, 0, 0.7))
	draw_circle(c, rad, Color(0.95, 0.85, 0.4))
	draw_string(font, c + Vector2(-20, 6), str(n), HORIZONTAL_ALIGNMENT_CENTER, 40, 16, Color(0.15, 0.1, 0.05))
	var t := title + ("  (ver)" if _hover else "")
	draw_string_outline(font, Vector2(-s.x / 2.0 - 30, s.y / 2.0 + 22), t, HORIZONTAL_ALIGNMENT_CENTER, s.x + 60, 13, 4, Color(0, 0, 0, 0.8))
	draw_string(font, Vector2(-s.x / 2.0 - 30, s.y / 2.0 + 22), t, HORIZONTAL_ALIGNMENT_CENTER, s.x + 60, 13, Color.WHITE)


func _rounded(r: Rect2, fill: Color, border: Color) -> void:
	var sb := StyleBoxFlat.new()
	sb.bg_color = fill
	sb.border_color = border
	sb.set_border_width_all(1 if border.a > 0 else 0)
	sb.set_corner_radius_all(6)
	draw_style_box(sb, r)
