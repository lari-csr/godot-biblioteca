class_name SkillBar
extends Control
## Ícones das habilidades com o tempo de recarga (pizza escura + segundos).
## Ligue com setup(skill_set, teclas).

@export var slot_size: float = 22.0
@export var gap: float = 4.0

var skill_set: SkillSet
var keys: Array[String] = []


func setup(s: SkillSet, key_names: Array[String]) -> void:
	skill_set = s
	keys = key_names
	custom_minimum_size = Vector2((slot_size + gap) * s.skills.size(), slot_size + 10)
	size = custom_minimum_size


func _process(_delta: float) -> void:
	queue_redraw()


func _draw() -> void:
	if not skill_set:
		return
	var font := ThemeDB.fallback_font
	for i in skill_set.skills.size():
		var s := skill_set.skills[i]
		var r := Rect2(Vector2(i * (slot_size + gap), 0), Vector2(slot_size, slot_size))
		var c := r.get_center()
		draw_rect(r, Color(0.06, 0.06, 0.1, 0.9))
		draw_icon(self, s.kind, c, s.color)
		var left := skill_set.remaining(i)
		if left > 0.0:
			# pizza escura do tempo que falta
			var k := skill_set.cooldown_ratio(i)
			var pts := PackedVector2Array([c])
			var n := 20
			for j in n + 1:
				var a := -PI / 2.0 + TAU * k * j / n
				pts.append(c + Vector2.from_angle(a) * slot_size)
			draw_set_transform(Vector2.ZERO)
			_draw_clipped_pie(r, pts)
			var t := "%d" % ceili(left)
			var w := font.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, 8).x
			draw_string_outline(font, c + Vector2(-w / 2.0, 3), t, HORIZONTAL_ALIGNMENT_LEFT, -1, 8, 3, Color.BLACK)
			draw_string(font, c + Vector2(-w / 2.0, 3), t, HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color.WHITE)
		var border := s.color if left <= 0.0 else Color(0.35, 0.35, 0.4)
		if left <= 0.0 and skill_set.stamina and not skill_set.stamina.can_spend(s.stamina_cost):
			border = Color(0.9, 0.3, 0.3)
		draw_rect(r, border, false, 1.0)
		if i < keys.size():
			var kw := font.get_string_size(keys[i], HORIZONTAL_ALIGNMENT_LEFT, -1, 8).x
			draw_string_outline(font, Vector2(c.x - kw / 2.0, r.end.y + 8), keys[i], HORIZONTAL_ALIGNMENT_LEFT, -1, 8, 3, Color.BLACK)
			draw_string(font, Vector2(c.x - kw / 2.0, r.end.y + 8), keys[i], HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color(1, 0.9, 0.6))


## A pizza pode sair do quadrado: corta pelos lados.
func _draw_clipped_pie(r: Rect2, pts: PackedVector2Array) -> void:
	var clipped := Geometry2D.intersect_polygons(pts, PackedVector2Array([r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)]))
	for p in clipped:
		draw_colored_polygon(p, Color(0, 0, 0, 0.65))


## Ícone da habilidade (desenhado).
static func draw_icon(ci: CanvasItem, kind: SkillData.Kind, c: Vector2, col: Color) -> void:
	match kind:
		SkillData.Kind.SPIN:
			ci.draw_arc(c, 6.5, 0.3, TAU - 0.3, 16, col, 2.0)
			ci.draw_colored_polygon(PackedVector2Array([c + Vector2(6.5, -4), c + Vector2(9, 0.5), c + Vector2(4, 0.5)]), col)
		SkillData.Kind.DASH:
			for i in 3:
				ci.draw_line(c + Vector2(-7, -3 + i * 3), c + Vector2(1, -3 + i * 3), Color(col, 0.5 + i * 0.2), 1.0)
			ci.draw_colored_polygon(PackedVector2Array([c + Vector2(2, -5), c + Vector2(8, 0), c + Vector2(2, 5)]), col)
		SkillData.Kind.FIREBALL:
			ci.draw_circle(c + Vector2(1, 1), 4.5, col)
			ci.draw_circle(c + Vector2(2, 2), 2.0, Color(1, 0.95, 0.6))
			ci.draw_colored_polygon(PackedVector2Array([c + Vector2(-3, -2), c + Vector2(-8, -6), c + Vector2(-1, -4)]), Color(col, 0.7))
