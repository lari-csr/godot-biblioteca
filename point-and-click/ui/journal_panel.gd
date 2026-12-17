class_name JournalPanel
extends Panel
## Diário com as pistas encontradas. open(pistas) mostra; clique ou Esc fecha.

signal closed

var _label: Label


func _ready() -> void:
	visible = false
	mouse_filter = Control.MOUSE_FILTER_STOP
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.93, 0.88, 0.75)
	sb.border_color = Color(0.45, 0.3, 0.15)
	sb.set_border_width_all(3)
	sb.set_corner_radius_all(4)
	add_theme_stylebox_override("panel", sb)
	var title := Label.new()
	title.text = "Diário"
	title.position = Vector2(14, 8)
	var ts := LabelSettings.new()
	ts.font_size = 14
	ts.font_color = Color(0.35, 0.2, 0.1)
	title.label_settings = ts
	add_child(title)
	_label = Label.new()
	_label.position = Vector2(14, 32)
	_label.size = size - Vector2(28, 44)
	_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var ls := LabelSettings.new()
	ls.font_size = 9
	ls.font_color = Color(0.2, 0.15, 0.1)
	ls.line_spacing = 2
	_label.label_settings = ls
	add_child(_label)


func open(clues: PackedStringArray) -> void:
	_label.size = size - Vector2(28, 44)
	if clues.is_empty():
		_label.text = "Nenhuma pista ainda."
	else:
		var lines := PackedStringArray()
		for c in clues:
			lines.append("• " + c)
		_label.text = "\n\n".join(lines)
	visible = true


func close() -> void:
	if visible:
		visible = false
		closed.emit()


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		accept_event()
		close()
