class_name SkillSlotView
extends Control
## Espaço da barra de atalhos: tecla, habilidade, recarga e mana.
## Aceita soltar uma habilidade arrastada da árvore. Clique direito limpa.

var bar: SkillBar
var index: int = 0
var stats: CharacterStats


func _ready() -> void:
	custom_minimum_size = Vector2(54, 54)
	mouse_filter = Control.MOUSE_FILTER_STOP


func _process(_d: float) -> void:
	queue_redraw()
	var s := bar.slots[index] if bar and index < bar.slots.size() else null
	tooltip_text = "%s\n%s" % [s.display_name, s.summary()] if s else "Vazio: arraste uma habilidade ativa da árvore (K)"


func _draw() -> void:
	var r := Rect2(Vector2.ZERO, size)
	draw_rect(r, Color(0.1, 0.11, 0.17, 0.9))
	var s := bar.slots[index] if bar and index < bar.slots.size() else null
	var f := get_theme_default_font()
	if s:
		var c := size / 2.0
		draw_circle(c, 20, s.color.darkened(0.3))
		draw_string(f, c + Vector2(-7, 8), s.letter, HORIZONTAL_ALIGNMENT_LEFT, -1, 22, Color.WHITE)
		var ratio := bar.cooldown_ratio(s)
		if ratio > 0.0:
			draw_rect(Rect2(0, size.y * (1.0 - ratio), size.x, size.y * ratio), Color(0, 0, 0, 0.65))
			draw_string(f, Vector2(0, size.y - 6), Stat._num(ceilf(bar.cooldown_left(s))), HORIZONTAL_ALIGNMENT_CENTER, size.x, 14, Color.WHITE)
		elif stats and stats.mp < s.mana_cost:
			draw_rect(r, Color(0.1, 0.2, 0.6, 0.45))
	draw_rect(r, Color(0.4, 0.45, 0.6), false, 2.0)
	draw_string_outline(f, Vector2(4, 14), str(index + 1), HORIZONTAL_ALIGNMENT_LEFT, -1, 13, 3, Color.BLACK)
	draw_string(f, Vector2(4, 14), str(index + 1), HORIZONTAL_ALIGNMENT_LEFT, -1, 13, UiKit.GOLD)


func _can_drop_data(_p: Vector2, data: Variant) -> bool:
	return data is Dictionary and data.has("skill")


func _drop_data(_p: Vector2, data: Variant) -> void:
	bar.assign(index, data.skill)


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_RIGHT:
		bar.slots[index] = null
		bar.changed.emit()
