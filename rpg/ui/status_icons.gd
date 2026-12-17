class_name StatusIcons
extends Control
## Ícones dos efeitos ativos (letra, cor e segundos restantes).

@export var status: StatusEffects
@export var icon_size: float = 34.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_PASS
	custom_minimum_size = Vector2(icon_size * 6, icon_size + 14)


func _process(_d: float) -> void:
	queue_redraw()


func _draw() -> void:
	if status == null:
		return
	var f := get_theme_default_font()
	for i in status.active.size():
		var a: Dictionary = status.active[i]
		var e: StatusEffectData = a.effect
		var r := Rect2(i * (icon_size + 6), 0, icon_size, icon_size)
		draw_rect(r, Color(0.08, 0.08, 0.12, 0.85))
		var k := clampf(float(a.time) / e.duration, 0.0, 1.0)
		draw_rect(Rect2(r.position.x, r.end.y - r.size.y * k, r.size.x, r.size.y * k), Color(e.color, 0.35))
		draw_rect(r, e.color, false, 2.0)
		draw_string(f, r.position + Vector2(0, 24), e.letter, HORIZONTAL_ALIGNMENT_CENTER, icon_size, 18, Color.WHITE)
		draw_string(f, r.position + Vector2(0, icon_size + 12), "%ds" % ceili(float(a.time)), HORIZONTAL_ALIGNMENT_CENTER, icon_size, 11, Color(1, 1, 1, 0.8))


func _get_tooltip(p: Vector2) -> String:
	if status == null:
		return ""
	var i := int(p.x / (icon_size + 6))
	if i < status.active.size():
		var e: StatusEffectData = status.active[i].effect
		return "%s: %s" % [e.display_name, e.describe()]
	return ""
