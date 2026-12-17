class_name DebugVars
extends CanvasLayer
## Mostra as variáveis do diálogo na tela (F1 liga e desliga).

@export var start_visible: bool = false

var state: DialogueState:
	set(v):
		if state and state.changed.is_connected(_refresh):
			state.changed.disconnect(_refresh)
		state = v
		if state:
			state.changed.connect(_refresh)
		_refresh()
## Outras coisas para mostrar (ex.: itens da demo): {"Itens": "chave"}.
var extra: Dictionary = {}:
	set(v):
		extra = v
		_refresh()

var _panel: PanelContainer
var _label: Label


func _ready() -> void:
	layer = 60
	_panel = PanelContainer.new()
	_panel.position = Vector2(10, 40)
	_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0, 0, 0, 0.78)
	sb.border_color = Color(1, 0.4, 1)
	sb.set_border_width_all(1)
	sb.set_content_margin_all(10)
	_panel.add_theme_stylebox_override("panel", sb)
	add_child(_panel)
	_label = Label.new()
	_label.add_theme_font_size_override("font_size", 14)
	_label.add_theme_color_override("font_color", Color(1, 0.8, 1))
	_panel.add_child(_label)
	visible = start_visible
	_refresh()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("debug_vars"):
		visible = not visible
		_refresh()


func _refresh() -> void:
	if not _label or not visible:
		return
	var t := tr("DEBUG_TITLE") + "\n"
	if state:
		var keys := state.vars.keys()
		keys.sort()
		for k in keys:
			t += "  %s = %s\n" % [k, str(state.vars[k])]
		if keys.is_empty():
			t += "  (vazio)\n"
		t += tr("DEBUG_AFFINITY") + "\n"
		for k in state.affinity:
			t += "  %s: %+d\n" % [k, int(state.affinity[k])]
		t += tr("DEBUG_VISITS") + "\n"
		for k in state.visits_count:
			t += "  %s: %d\n" % [k, int(state.visits_count[k])]
	for k in extra:
		t += "%s: %s\n" % [tr(k), str(extra[k])]
	_label.text = t
