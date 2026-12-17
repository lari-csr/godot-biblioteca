class_name HiddenObjectGame
extends Node2D
## Cena de objetos escondidos. Os HiddenTarget filhos são os objetos a achar
## (cada um sorteia um lugar). O resto dos filhos é o cenário.
## Interface (lista, dica, tempo) criada aqui.

signal target_found(target: HiddenTarget)
signal penalty_started
signal completed(time: float)

## Mostra silhuetas em vez de nomes na lista.
@export var show_silhouettes: bool = false
## Segundos de espera entre uma dica e outra.
@export var hint_cooldown: float = 20.0
## Quanto tempo o objeto brilha.
@export var hint_glow_time: float = 3.0
## Cliques errados seguidos até a penalidade.
@export var wrong_limit: int = 4
## Segundos sem poder clicar na penalidade.
@export var penalty_time: float = 4.0
## Segundos somados ao tempo na penalidade.
@export var penalty_seconds: float = 10.0
## 0 = sorteio diferente a cada partida.
@export var random_seed: int = 0
@export_file("*.tscn") var menu_scene: String = ""

const LIST_HEIGHT := 56.0

var targets: Array[HiddenTarget] = []
var elapsed: float = 0.0
var wrong_streak: int = 0
var hint_left: float = 0.0
var penalty_left: float = 0.0
var finished: bool = false
var debug: bool = false

var list: HiddenList
var cursor: AdventureCursor
var _hint_button: Button
var _mode_button: Button
var _time_label: Label
var _message: Label
var _win: Panel
var _fx: Node2D
var _marks: Array[Dictionary] = []  # cliques errados: {pos, life}


func _ready() -> void:
	for n in find_children("*", "HiddenTarget", true, false):
		targets.append(n as HiddenTarget)
	var rng := RandomNumberGenerator.new()
	if random_seed != 0:
		rng.seed = random_seed
	else:
		rng.randomize()
	for t in targets:
		t.place_random(rng)
	_build_ui()


func _build_ui() -> void:
	var ui := CanvasLayer.new()
	ui.layer = 10
	add_child(ui)
	list = HiddenList.new()
	list.position = Vector2(0, 360 - LIST_HEIGHT)
	list.size = Vector2(520, LIST_HEIGHT)
	list.silhouettes = show_silhouettes
	for t in targets:
		list.items.append(t.item)
	ui.add_child(list)
	var side := ColorRect.new()
	side.color = Color(0.1, 0.08, 0.06, 0.95)
	side.position = Vector2(520, 360 - LIST_HEIGHT)
	side.size = Vector2(120, LIST_HEIGHT)
	ui.add_child(side)
	_hint_button = _button(ui, "Dica (H)", Vector2(528, 360 - LIST_HEIGHT + 6), Vector2(104, 20))
	_hint_button.pressed.connect(use_hint)
	_mode_button = _button(ui, "", Vector2(528, 360 - LIST_HEIGHT + 30), Vector2(104, 20))
	_mode_button.pressed.connect(toggle_silhouettes)
	_update_mode_text()
	_time_label = _label(ui, 10, Color(1, 0.95, 0.8), Vector2(530, 6), Vector2(104, 14))
	_time_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	var help := _label(ui, 7, Color(1, 1, 1, 0.6), Vector2(6, 4), Vector2(420, 12))
	help.text = "Clique nos objetos da lista   H: dica   F1: áreas   Esc: menu"
	_message = _label(ui, 12, Color(1, 0.6, 0.5), Vector2(0, 250), Vector2(640, 20))
	_message.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_fx = Node2D.new()
	ui.add_child(_fx)
	_fx.draw.connect(_draw_marks)
	_win = Panel.new()
	_win.position = Vector2(170, 100)
	_win.size = Vector2(300, 120)
	_win.visible = false
	ui.add_child(_win)
	var top := CanvasLayer.new()
	top.layer = 20
	add_child(top)
	cursor = AdventureCursor.new()
	cursor.mode = AdventureCursor.Mode.LOOK
	top.add_child(cursor)


func _button(parent: Node, text: String, pos: Vector2, size: Vector2) -> Button:
	var b := Button.new()
	b.text = text
	b.position = pos
	b.size = size
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_size_override("font_size", 9)
	parent.add_child(b)
	return b


func _label(parent: Node, font_size: int, color: Color, pos: Vector2, size: Vector2) -> Label:
	var l := Label.new()
	var ls := LabelSettings.new()
	ls.font_size = font_size
	ls.font_color = color
	ls.outline_size = 3
	ls.outline_color = Color(0, 0, 0, 0.85)
	l.label_settings = ls
	l.position = pos
	l.size = size
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(l)
	return l


func _process(delta: float) -> void:
	if not finished:
		elapsed += delta
	hint_left = maxf(0.0, hint_left - delta)
	if penalty_left > 0.0:
		penalty_left = maxf(0.0, penalty_left - delta)
		_message.text = "Muitos cliques errados! Espere %d s" % ceili(penalty_left)
		if penalty_left == 0.0:
			_message.text = ""
	_hint_button.disabled = hint_left > 0.0 or finished
	_hint_button.text = "Dica (H)" if hint_left <= 0.0 else "Dica em %d s" % ceili(hint_left)
	_time_label.text = "%d:%02d" % [int(elapsed) / 60, int(elapsed) % 60]
	cursor.mode = AdventureCursor.Mode.WAIT if penalty_left > 0.0 else AdventureCursor.Mode.LOOK
	for i in range(_marks.size() - 1, -1, -1):
		_marks[i].life -= delta
		if _marks[i].life <= 0.0:
			_marks.remove_at(i)
	_fx.queue_redraw()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("debug_areas"):
		set_debug(not debug)
	elif event.is_action_pressed("hint"):
		use_hint()
	elif event.is_action_pressed("back") and menu_scene != "":
		get_tree().change_scene_to_file(menu_scene)
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		click(event.position)


## Clique na cena. Devolve o objeto achado (ou null).
func click(p: Vector2) -> HiddenTarget:
	if finished or penalty_left > 0.0 or p.y > 360 - LIST_HEIGHT:
		return null
	# O de cima (último na árvore) primeiro.
	for i in range(targets.size() - 1, -1, -1):
		var t := targets[i]
		if t.hit(p):
			_find(t)
			return t
	wrong_streak += 1
	_marks.append({"pos": p, "life": 0.5})
	if wrong_streak >= wrong_limit:
		wrong_streak = 0
		penalty_left = penalty_time
		elapsed += penalty_seconds
		penalty_started.emit()
	return null


func _find(t: HiddenTarget) -> void:
	wrong_streak = 0
	t.found = true
	t.glow = 0.0
	target_found.emit(t)
	# O objeto voa até o nome dele na lista e some.
	var idx := targets.find(t)
	var tw := t.create_tween()
	tw.tween_property(t, "scale", Vector2.ONE * 1.6, 0.12)
	tw.tween_property(t, "global_position", list.entry_center(idx), 0.45).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	tw.parallel().tween_property(t, "scale", Vector2.ONE * 0.6, 0.45)
	tw.tween_callback(func() -> void:
		t.visible = false
		list.mark(t.item))
	if remaining() == 0:
		finished = true
		_show_win()


func remaining() -> int:
	var n := 0
	for t in targets:
		if not t.found:
			n += 1
	return n


## Faz um objeto não achado brilhar. Devolve ele (ou null se não pode agora).
func use_hint() -> HiddenTarget:
	if hint_left > 0.0 or finished:
		return null
	var left: Array[HiddenTarget] = []
	for t in targets:
		if not t.found:
			left.append(t)
	if left.is_empty():
		return null
	var t: HiddenTarget = left.pick_random()
	hint_left = hint_cooldown
	var tw := t.create_tween()
	for k in 3:
		tw.tween_property(t, "glow", 1.0, hint_glow_time / 6.0)
		tw.tween_property(t, "glow", 0.3, hint_glow_time / 6.0)
	tw.tween_property(t, "glow", 0.0, 0.2)
	return t


func toggle_silhouettes() -> void:
	show_silhouettes = not show_silhouettes
	list.silhouettes = show_silhouettes
	_update_mode_text()


func _update_mode_text() -> void:
	_mode_button.text = "Ver nomes" if show_silhouettes else "Ver silhuetas"


func set_debug(on: bool) -> void:
	debug = on
	for t in targets:
		t.show_debug = on


func _draw_marks() -> void:
	for m in _marks:
		var p: Vector2 = m.pos
		var a: float = m.life / 0.5
		_fx.draw_line(p + Vector2(-5, -5), p + Vector2(5, 5), Color(1, 0.3, 0.3, a), 2.0)
		_fx.draw_line(p + Vector2(-5, 5), p + Vector2(5, -5), Color(1, 0.3, 0.3, a), 2.0)


func _show_win() -> void:
	completed.emit(elapsed)
	_win.visible = true
	var l := _label(_win, 14, Color(1, 0.95, 0.6), Vector2(0, 16), Vector2(300, 20))
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.text = "Achou tudo!"
	var t := _label(_win, 10, Color.WHITE, Vector2(0, 44), Vector2(300, 16))
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	t.text = "Tempo: %d:%02d" % [int(elapsed) / 60, int(elapsed) % 60]
	var again := _button(_win, "Jogar de novo", Vector2(40, 78), Vector2(100, 24))
	again.pressed.connect(func() -> void: get_tree().reload_current_scene())
	if menu_scene != "":
		var menu := _button(_win, "Menu", Vector2(160, 78), Vector2(100, 24))
		menu.pressed.connect(func() -> void: get_tree().change_scene_to_file(menu_scene))
