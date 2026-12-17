class_name Toast
extends Control
## Avisos que descem do topo, um de cada vez (ex.: conquista liberada).
## Uso: toast.show_message("Conquista!", "Primeiro clique", Color.GOLD)

@export var width: float = 360.0
@export var duration: float = 3.0
@export var margin_top: float = 16.0

var _queue: Array[Array] = []
var _busy: bool = false


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_FULL_RECT)


func show_message(title: String, text: String, color: Color = Color.GOLD) -> void:
	_queue.append([title, text, color])
	if not _busy:
		_next()


func _next() -> void:
	if _queue.is_empty():
		_busy = false
		return
	_busy = true
	var item: Array = _queue.pop_front()
	var panel := _make_panel(item[0], item[1], item[2])
	add_child(panel)
	panel.reset_size()
	var x := (size.x - width) / 2.0
	panel.position = Vector2(x, -100.0)
	var tw := create_tween()
	tw.tween_property(panel, "position:y", margin_top, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_interval(duration)
	tw.tween_property(panel, "position:y", -110.0, 0.3).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.tween_callback(panel.queue_free)
	tw.tween_callback(_next)


func _make_panel(title: String, text: String, color: Color) -> PanelContainer:
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(width, 0)
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.08, 0.08, 0.14, 0.95)
	sb.border_color = color
	sb.set_border_width_all(3)
	sb.set_corner_radius_all(10)
	sb.set_content_margin_all(12)
	panel.add_theme_stylebox_override("panel", sb)
	var box := VBoxContainer.new()
	panel.add_child(box)
	var t := Label.new()
	t.text = title
	t.add_theme_color_override("font_color", color)
	t.add_theme_font_size_override("font_size", 15)
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(t)
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", 20)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	# largura fixa: sem isso o texto quebra letra a letra e o painel fica altíssimo
	l.custom_minimum_size.x = width - 24.0
	box.add_child(l)
	return panel
