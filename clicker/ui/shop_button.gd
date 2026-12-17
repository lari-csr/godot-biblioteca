class_name ShopButton
extends Button
## Botão de loja desenhado em código: ícone, nome, info, preço e quantidade.
## Sem dinheiro: fica escurecido e mostra "faltam X".

@export var icon_color: Color = Color.WHITE
## Lados do ícone (0 = círculo).
@export var icon_sides: int = 4
@export var row_height: float = 70.0

var title: String = ""
var info: String = ""
var cost_text: String = ""
var count_text: String = ""
var missing_text: String = ""
var affordable: bool = true
var locked: bool = false


func _ready() -> void:
	custom_minimum_size = Vector2(0, row_height)
	focus_mode = Control.FOCUS_NONE
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	for st in ["normal", "hover", "pressed", "disabled"]:
		var sb := StyleBoxFlat.new()
		sb.set_corner_radius_all(8)
		sb.bg_color = {"normal": Color(0.13, 0.14, 0.22), "hover": Color(0.19, 0.2, 0.32),
			"pressed": Color(0.1, 0.11, 0.18), "disabled": Color(0.1, 0.1, 0.14)}[st]
		sb.border_color = Color(1, 1, 1, 0.08)
		sb.set_border_width_all(1)
		add_theme_stylebox_override(st, sb)


func set_data(p_title: String, p_info: String, p_cost: String, p_count: String,
		p_affordable: bool, p_missing: String = "") -> void:
	if p_title == title and p_info == info and p_cost == cost_text and p_count == count_text \
			and p_affordable == affordable and p_missing == missing_text:
		return
	title = p_title
	info = p_info
	cost_text = p_cost
	count_text = p_count
	affordable = p_affordable
	missing_text = p_missing
	queue_redraw()


## Sacode o botão (ex.: clicou sem dinheiro).
func nudge() -> void:
	# gira um pouco (mexer na posição brigaria com o container)
	pivot_offset = size / 2.0
	var tw := create_tween()
	tw.tween_property(self, "rotation", 0.03, 0.04)
	tw.tween_property(self, "rotation", -0.03, 0.06)
	tw.tween_property(self, "rotation", 0.0, 0.05)


func _draw() -> void:
	var font := get_theme_default_font()
	var dim := 1.0 if affordable and not locked else 0.45
	var white := Color(1, 1, 1, dim)
	var gray := Color(0.7, 0.72, 0.85, dim)
	var h := size.y
	# ícone
	var c := Vector2(h * 0.5, h * 0.5)
	var col := icon_color if not locked else Color(0.3, 0.3, 0.35)
	col = col.darkened(0.0 if dim == 1.0 else 0.5)
	draw_circle(c, h * 0.34, col.darkened(0.6))
	_draw_icon(c, h * 0.24, col)
	var x := h + 2.0
	draw_string(font, Vector2(x, 25), title, HORIZONTAL_ALIGNMENT_LEFT, size.x - x - 70, 18, white)
	draw_string(font, Vector2(x, 44), info, HORIZONTAL_ALIGNMENT_LEFT, size.x - x - 8, 13, gray)
	var cost_col := Color(1.0, 0.85, 0.35) if affordable else Color(0.85, 0.5, 0.45)
	if locked:
		cost_col = Color(0.5, 0.5, 0.55)
	draw_string(font, Vector2(x, 63), cost_text, HORIZONTAL_ALIGNMENT_LEFT, size.x - x - 8, 15, cost_col)
	if missing_text != "":
		draw_string(font, Vector2(x, 63), missing_text, HORIZONTAL_ALIGNMENT_RIGHT, size.x - x - 10, 13, Color(0.95, 0.55, 0.5))
	if count_text != "":
		draw_string(font, Vector2(0, 34), count_text, HORIZONTAL_ALIGNMENT_RIGHT, size.x - 10, 26, Color(1, 1, 1, 0.35 + 0.5 * dim))


func _draw_icon(c: Vector2, r: float, col: Color) -> void:
	if locked:
		draw_string(get_theme_default_font(), c + Vector2(-6, 7), "?", HORIZONTAL_ALIGNMENT_LEFT, -1, 22, Color(0.6, 0.6, 0.65))
		return
	if icon_sides < 3:
		draw_circle(c, r, col)
		return
	var pts := PackedVector2Array()
	for i in icon_sides:
		pts.append(c + Vector2.from_angle(-PI / 2.0 + i * TAU / icon_sides) * r)
	draw_colored_polygon(pts, col)
	pts.append(pts[0])
	draw_polyline(pts, col.lightened(0.5), 2.0)
