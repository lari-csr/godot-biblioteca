class_name PileBrowser
extends CanvasLayer
## Tela por cima que mostra cartas em grade (ver o descarte, escolher carta).
## Com pick = true, clicar numa carta emite card_picked.

signal card_picked(card: CardData)
signal closed

@export var card_scene: PackedScene = preload("res://card/card_view.tscn")
@export var columns: int = 7
@export var card_scale: float = 0.8

var pick: bool = false
var _views: Array[CardView] = []
var _focus: int = 0
var _root: Control
var _title: Label
var _holder: Node2D
var _scroll: float = 0.0


func _ready() -> void:
	layer = 50
	visible = false
	_root = Control.new()
	_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_root)
	var bg := ColorRect.new()
	bg.color = Color(0, 0, 0, 0.82)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(bg)
	_title = Label.new()
	_title.position = Vector2(0, 16)
	_title.size = Vector2(1280, 30)
	_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title.add_theme_font_size_override("font_size", 22)
	_root.add_child(_title)
	var hint := Label.new()
	hint.text = "Clique fora, Esc ou B para fechar   Roda do mouse: rolar"
	hint.position = Vector2(0, 690)
	hint.size = Vector2(1280, 20)
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.add_theme_font_size_override("font_size", 12)
	hint.modulate.a = 0.7
	_root.add_child(hint)
	_holder = Node2D.new()
	add_child(_holder)
	_root.gui_input.connect(_on_gui_input)


## Abre mostrando as cartas. p_pick: clicar escolhe a carta.
func open(title: String, cards: Array[CardData], p_pick: bool = false) -> void:
	pick = p_pick
	_title.text = title + ("" if cards.size() > 0 else "  (vazio)")
	for v in _views:
		v.queue_free()
	_views.clear()
	_scroll = 0.0
	_holder.position = Vector2.ZERO
	var step := CardView.SIZE * card_scale + Vector2(18, 18)
	var left := 640.0 - (mini(columns, cards.size()) - 1) * step.x / 2.0
	for i in cards.size():
		var v := card_scene.instantiate() as CardView
		v.data = cards[i]
		_holder.add_child(v)
		v.snap(Vector2(left + (i % columns) * step.x, 80 + step.y / 2.0 + (i / columns) * step.y), 0.0, Vector2.ONE * card_scale)
		_views.append(v)
	_focus = 0
	_update_focus()
	visible = true


func close() -> void:
	visible = false
	closed.emit()


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	get_viewport().set_input_as_handled()
	if event.is_action_pressed("cancel") or event.is_action_pressed("view_discard"):
		close()
	elif event.is_action_pressed("nav_left"):
		_move(-1)
	elif event.is_action_pressed("nav_right"):
		_move(1)
	elif event.is_action_pressed("nav_up"):
		_move(-columns)
	elif event.is_action_pressed("nav_down"):
		_move(columns)
	elif event.is_action_pressed("confirm"):
		if pick and _focus < _views.size():
			_pick(_views[_focus].data)
		else:
			close()


func _on_gui_input(event: InputEvent) -> void:
	var mb := event as InputEventMouseButton
	if mb and mb.pressed:
		if mb.button_index == MOUSE_BUTTON_WHEEL_UP:
			_set_scroll(_scroll + 40)
		elif mb.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			_set_scroll(_scroll - 40)
		elif mb.button_index == MOUSE_BUTTON_LEFT:
			for v in _views:
				if v.contains(mb.position):
					if pick:
						_pick(v.data)
					return
			close()
	var mm := event as InputEventMouseMotion
	if mm:
		for i in _views.size():
			if _views[i].contains(mm.position):
				_focus = i
				_update_focus()


func _pick(c: CardData) -> void:
	card_picked.emit(c)
	close()


func _move(d: int) -> void:
	if _views.is_empty():
		return
	_focus = clampi(_focus + d, 0, _views.size() - 1)
	_update_focus()
	# Rola até a carta com foco.
	var y := _views[_focus].position.y + _scroll
	if y > 600:
		_set_scroll(_scroll - (y - 600))
	elif y < 150:
		_set_scroll(_scroll + (150 - y))


func _set_scroll(v: float) -> void:
	var rows := ceili(float(_views.size()) / columns)
	var content := rows * (CardView.SIZE.y * card_scale + 18)
	_scroll = clampf(v, minf(0.0, 600.0 - content), 0.0)
	_holder.position.y = _scroll


func _update_focus() -> void:
	for i in _views.size():
		var on := i == _focus
		_views[i].glow = on and pick
		_views[i].z_index = 10 if on else 0
		_views[i].target_scale = Vector2.ONE * card_scale * (1.12 if on else 1.0)
