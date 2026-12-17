class_name GameWindow
extends PanelContainer
## Janela com título e botão de fechar. Ponha o conteúdo em `body`.

signal closed

var body: VBoxContainer
var _title: Label


func _init(title: String = "", min_size: Vector2 = Vector2(600, 400)) -> void:
	custom_minimum_size = min_size
	add_theme_stylebox_override("panel", UiKit.panel_style())
	mouse_filter = Control.MOUSE_FILTER_STOP
	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 10)
	add_child(root)
	var head := HBoxContainer.new()
	root.add_child(head)
	_title = UiKit.label(title, 22, UiKit.GOLD)
	_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(_title)
	head.add_child(UiKit.button("✕  Esc", close))
	body = VBoxContainer.new()
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", 8)
	root.add_child(body)
	visible = false


func set_title(t: String) -> void:
	_title.text = t


func open() -> void:
	visible = true
	refresh()
	reset_size()
	_center.call_deferred()


func close() -> void:
	if visible:
		visible = false
		closed.emit()


## Para as subclasses atualizarem o conteúdo ao abrir.
func refresh() -> void:
	pass


func _center() -> void:
	reset_size()
	position = (get_viewport_rect().size - size) / 2.0
