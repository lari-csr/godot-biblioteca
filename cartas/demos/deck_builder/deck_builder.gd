extends Node2D
## Demo de montar baralho: coleção à esquerda, baralho à direita.
## Clique na carta para pôr, clique direito (ou na lista) para tirar. Salvar grava
## em user://deck.cfg, e a demo de batalha usa esse baralho.

@export var library: CardLibrary
@export var starter_deck: DeckData
@export var max_size: int = 20
@export var min_size: int = 8
@export var max_copies: int = 4
@export var columns: int = 5
@export var card_scene: PackedScene = preload("res://card/card_view.tscn")
@export_file("*.tscn") var menu_scene: String = "res://menu/main_menu.tscn"

const CARD_SCALE := 0.74

var deck: Array[CardData] = []
var saved: bool = true
var _views: Array[CardView] = []
var _focus: int = 0
var _badges: Node2D
var _list: VBoxContainer
var _title: Label
var _status: Label
var _save_button: Button


func _ready() -> void:
	_build()
	deck = SavedDeck.load_cards()
	if deck.is_empty():
		deck.assign(starter_deck.cards)
	_refresh()
	saved = SavedDeck.exists()
	_update_status()


func _build() -> void:
	var bg := ColorRect.new()
	bg.color = Color(0.14, 0.13, 0.18)
	bg.size = Vector2(1280, 720)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bg)
	var step := CardView.SIZE * CARD_SCALE + Vector2(14, 18)
	for i in library.cards.size():
		var cv := card_scene.instantiate() as CardView
		cv.data = library.cards[i]
		add_child(cv)
		cv.snap(Vector2(110 + (i % columns) * step.x, 175 + (i / columns) * step.y), 0.0, Vector2.ONE * CARD_SCALE)
		_views.append(cv)
	_badges = Node2D.new()
	_badges.z_index = 20
	_badges.draw.connect(_draw_badges)
	add_child(_badges)

	var ui := CanvasLayer.new()
	add_child(ui)
	var t := _label(ui, "Coleção", Vector2(30, 28), 24)
	t.size.x = 760
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var help := _label(ui, "Clique: pôr no baralho   Direito: tirar   Controle: setas, A põe, X tira, Y salva   Esc: menu", Vector2(30, 690), 12)
	help.modulate.a = 0.6
	var panel := Panel.new()
	panel.position = Vector2(860, 20)
	panel.size = Vector2(400, 680)
	ui.add_child(panel)
	_title = _label(panel, "", Vector2(0, 10), 22)
	_title.size.x = 400
	_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var scroll := ScrollContainer.new()
	scroll.position = Vector2(16, 50)
	scroll.size = Vector2(368, 500)
	panel.add_child(scroll)
	_list = VBoxContainer.new()
	_list.custom_minimum_size.x = 350
	scroll.add_child(_list)
	_status = _label(panel, "", Vector2(0, 560), 14)
	_status.size.x = 400
	_status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_save_button = _button(panel, "Salvar (Y)", Vector2(16, 600), save)
	_button(panel, "Inicial", Vector2(140, 600), func() -> void:
		deck.assign(starter_deck.cards)
		_changed())
	_button(panel, "Menu", Vector2(264, 600), _go_menu)
	_button(panel, "Limpar", Vector2(140, 640), func() -> void:
		deck.clear()
		_changed())


func _button(parent: Node, text: String, pos: Vector2, cb: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.position = pos
	b.size = Vector2(120, 34)
	b.focus_mode = Control.FOCUS_NONE
	b.pressed.connect(cb)
	parent.add_child(b)
	return b


func _label(parent: Node, text: String, pos: Vector2, font_size: int) -> Label:
	var l := Label.new()
	l.text = text
	l.position = pos
	l.size = Vector2(1200, 30)
	l.add_theme_font_size_override("font_size", font_size)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(l)
	return l


# --- Regras ---

func copies(c: CardData) -> int:
	return deck.count(c)


## Põe uma carta. Devolve o motivo se não deu ("" = deu).
func add(c: CardData) -> String:
	if deck.size() >= max_size:
		return "Baralho cheio (%d)" % max_size
	if copies(c) >= max_copies:
		return "Máximo de %d cópias" % max_copies
	deck.append(c)
	_changed()
	return ""


func remove(c: CardData) -> bool:
	var i := deck.find(c)
	if i < 0:
		return false
	deck.remove_at(i)
	_changed()
	return true


func save() -> bool:
	if deck.size() < min_size:
		_fail(_views[_focus].global_position, "Mínimo de %d cartas" % min_size)
		return false
	SavedDeck.save(deck)
	saved = true
	Sfx.play("shuffle")
	_update_status()
	return true


func _changed() -> void:
	saved = false
	_refresh()


func _refresh() -> void:
	# Lista agrupada (na ordem da coleção).
	for c in _list.get_children():
		c.queue_free()
	for card in library.cards:
		var n := copies(card)
		if n == 0:
			continue
		var b := Button.new()
		b.text = "%d  %s   x%d" % [card.cost, card.display_name, n]
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.focus_mode = Control.FOCUS_NONE
		b.add_theme_color_override("font_color", card.type_color().lightened(0.4))
		b.tooltip_text = "Clique para tirar uma"
		b.pressed.connect(func() -> void:
			remove(card)
			Sfx.play("flip"))
		_list.add_child(b)
	for i in _views.size():
		var cv := _views[i]
		cv.playable = copies(cv.data) < max_copies and deck.size() < max_size
	_update_status()
	_badges.queue_redraw()


func _update_status() -> void:
	_title.text = "Seu baralho (%d/%d)" % [deck.size(), max_size]
	_status.text = "Salvo" if saved else "Não salvo"
	_status.modulate = Color(0.6, 1, 0.6) if saved else Color(1, 0.8, 0.5)


func _fail(pos: Vector2, msg: String) -> void:
	Sfx.play("error")
	FloatingText.spawn(self, pos + Vector2(0, -60), msg, Color(1, 0.5, 0.4), 20)


func _draw_badges() -> void:
	var font := ThemeDB.fallback_font
	for cv in _views:
		var n := copies(cv.data)
		if n == 0:
			continue
		var c := cv.position + Vector2(CardView.SIZE.x, CardView.SIZE.y) * CARD_SCALE / 2.0 - Vector2(6, 6)
		_badges.draw_circle(c, 16, Color(0, 0, 0, 0.7))
		_badges.draw_circle(c, 14, Color(0.95, 0.8, 0.3))
		_badges.draw_string(font, c + Vector2(-20, 6), "x%d" % n, HORIZONTAL_ALIGNMENT_CENTER, 40, 15, Color(0.15, 0.1, 0.05))


# --- Entrada ---

func _process(_delta: float) -> void:
	var m := get_global_mouse_position()
	for i in _views.size():
		if _views[i].contains(m) and i != _focus:
			_set_focus(i)
	for i in _views.size():
		var on := i == _focus
		_views[i].target_scale = Vector2.ONE * CARD_SCALE * (1.1 if on else 1.0)
		_views[i].z_index = 10 if on else 0
		_views[i].glow = on


func _set_focus(i: int) -> void:
	_focus = clampi(i, 0, _views.size() - 1)
	Sfx.play("hover")


func _unhandled_input(event: InputEvent) -> void:
	var mb := event as InputEventMouseButton
	if mb and mb.pressed and (mb.button_index == MOUSE_BUTTON_LEFT or mb.button_index == MOUSE_BUTTON_RIGHT):
		for cv in _views:
			if cv.contains(mb.position):
				_act(cv, mb.button_index == MOUSE_BUTTON_LEFT)
				return
	if event.is_action_pressed("nav_left"):
		_set_focus(_focus - 1)
	elif event.is_action_pressed("nav_right"):
		_set_focus(_focus + 1)
	elif event.is_action_pressed("nav_up"):
		_set_focus(_focus - columns)
	elif event.is_action_pressed("nav_down"):
		_set_focus(_focus + columns)
	elif event.is_action_pressed("confirm"):
		_act(_views[_focus], true)
	elif event.is_action_pressed("view_discard"):
		_act(_views[_focus], false)
	elif event.is_action_pressed("end_turn"):
		save()
	elif event.is_action_pressed("cancel"):
		_go_menu()


func _act(cv: CardView, adding: bool) -> void:
	if adding:
		var why := add(cv.data)
		if why == "":
			Sfx.play("play")
			FloatingText.spawn(self, cv.global_position + Vector2(0, -60), "+1", Color(0.5, 1, 0.6), 22)
		else:
			cv.shake()
			_fail(cv.global_position, why)
	elif remove(cv.data):
		Sfx.play("flip")
		FloatingText.spawn(self, cv.global_position + Vector2(0, -60), "-1", Color(1, 0.7, 0.5), 22)


func _go_menu() -> void:
	get_tree().change_scene_to_file(menu_scene)
