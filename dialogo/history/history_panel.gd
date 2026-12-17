class_name HistoryPanel
extends CanvasLayer
## Histórico das falas já lidas. open(state.history) mostra; H, Esc ou clique fecha.

signal closed

var _root: Control
var _text: RichTextLabel
var _title: Label


func _ready() -> void:
	layer = 40
	visible = false
	_root = Control.new()
	_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_STOP
	_root.gui_input.connect(func(e: InputEvent) -> void:
		var mb := e as InputEventMouseButton
		if mb and mb.pressed and mb.button_index == MOUSE_BUTTON_RIGHT:
			close())
	add_child(_root)
	var bg := ColorRect.new()
	bg.color = Color(0, 0, 0, 0.85)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(bg)
	_title = Label.new()
	_title.text = "HISTORY_TITLE"
	_title.position = Vector2(0, 24)
	_title.size = Vector2(1280, 40)
	_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title.add_theme_font_size_override("font_size", 30)
	_root.add_child(_title)
	_text = RichTextLabel.new()
	_text.bbcode_enabled = true
	_text.position = Vector2(160, 80)
	_text.size = Vector2(960, 560)
	_text.scroll_following = true
	_text.add_theme_font_size_override("normal_font_size", 20)
	_text.add_theme_font_size_override("bold_font_size", 20)
	_root.add_child(_text)
	var close_b := Button.new()
	close_b.text = "BTN_CLOSE"
	close_b.position = Vector2(580, 660)
	close_b.size = Vector2(120, 36)
	close_b.pressed.connect(close)
	_root.add_child(close_b)


## Mostra as falas. history: [{"name", "color", "text"}].
func open(history: Array[Dictionary]) -> void:
	var t := ""
	for h in history:
		var name: String = h.get("name", "")
		var c: Color = h.get("color", Color.WHITE)
		if name != "":
			t += "[b][color=#%s]%s[/color][/b]\n" % [c.to_html(false), name]
			t += "%s\n\n" % h.text
		else:
			t += "[color=#%s]%s[/color]\n\n" % [c.to_html(false), h.text]
	_text.text = t if t != "" else tr("HISTORY_EMPTY")
	visible = true


func toggle(history: Array[Dictionary]) -> void:
	if visible:
		close()
	else:
		open(history)


func close() -> void:
	if visible:
		visible = false
		closed.emit()


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event.is_action_pressed("history") or event.is_action_pressed("cancel"):
		close()
	get_viewport().set_input_as_handled()
