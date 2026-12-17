class_name Adventure
extends Node
## Controlador da aventura: carrega as salas, lê os cliques, roda as ações
## dos objetos, cuida do inventário, do close, do diário e do save.
## A interface (barra, texto, cursor) é criada aqui e fica entre as salas.

signal room_changed(room: Room)
signal ended(text: String)

## O menu marca antes de abrir a cena para continuar do save.
static var continue_requested: bool = false

@export_file("*.tscn") var start_room: String = ""
@export var start_entry: String = ""
## Desligado: jogo sem personagem (clicou, aconteceu).
@export var use_character: bool = true
## Combinações de itens.
@export var recipes: Array[RecipeData] = []
@export var wrong_combine_text: String = "Não dá para juntar isso."
@export var save_path: String = "user://adventure.cfg"
@export_file("*.tscn") var menu_scene: String = ""
## Tempo do escurecimento ao trocar de sala.
@export var fade_time: float = 0.25

const BAR_HEIGHT := 48.0

var state := WorldState.new()
var room: Room
var closeup: Room
var character: AdventureCharacter
var selected: ItemData
var busy: bool = false
var debug: bool = false

var bar: InventoryBar
var say_box: SayBox
var journal: JournalPanel
var cursor: AdventureCursor

var _room_holder: Node2D
var _closeup_layer: CanvasLayer
var _closeup_holder: Node2D
var _dim: ColorRect
var _back_button: Button
var _fade: ColorRect
var _fly_layer: Node2D
var _flying: Array[ItemData] = []
var _pending: Callable = Callable()
var _hover: Hotspot
var _title: Label
var _notice: Label
var _ending: Panel
var _debug_label: Label


func _ready() -> void:
	state.path = save_path
	_build()
	state.inventory_changed.connect(_refresh_bar)
	state.flags_changed.connect(_refresh_room)
	var room_path := start_room
	var entry := start_entry
	if continue_requested and state.load_save():
		room_path = state.room if state.room != "" else start_room
		entry = state.entry
	else:
		state.delete_save()
	continue_requested = false
	_refresh_bar()
	_load_room(room_path, entry)


# --- Interface ---

func _build() -> void:
	_room_holder = Node2D.new()
	_room_holder.name = "Rooms"
	add_child(_room_holder)
	if use_character:
		character = AdventureCharacter.new()
		character.name = "Character"
		character.arrived.connect(_on_arrived)
		add_child(character)

	_closeup_layer = CanvasLayer.new()
	_closeup_layer.layer = 5
	add_child(_closeup_layer)
	_dim = ColorRect.new()
	_dim.color = Color(0, 0, 0, 0.65)
	_dim.size = Vector2(640, 360)
	_dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_closeup_layer.add_child(_dim)
	_closeup_holder = Node2D.new()
	_closeup_layer.add_child(_closeup_holder)
	_back_button = _button(_closeup_layer, "Voltar (Esc)", Vector2(270, 282), Vector2(100, 22))
	_back_button.pressed.connect(close_closeup)
	_closeup_layer.visible = false

	var ui := CanvasLayer.new()
	ui.layer = 10
	add_child(ui)
	bar = InventoryBar.new()
	bar.position = Vector2(0, 360 - BAR_HEIGHT)
	bar.size = Vector2(560, BAR_HEIGHT)
	bar.item_clicked.connect(_on_item_clicked)
	ui.add_child(bar)
	var side := ColorRect.new()
	side.color = bar.bg_color
	side.position = Vector2(560, 360 - BAR_HEIGHT)
	side.size = Vector2(80, BAR_HEIGHT)
	ui.add_child(side)
	var jb := _button(ui, "Diário (J)", Vector2(566, 360 - BAR_HEIGHT + 12), Vector2(68, 24))
	jb.pressed.connect(toggle_journal)
	say_box = SayBox.new()
	say_box.position = Vector2(40, 228)
	say_box.size = Vector2(560, 78)
	ui.add_child(say_box)
	_title = _label(ui, 14, Color(1, 0.92, 0.6), Vector2(0, 8), Vector2(640, 20))
	_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_notice = _label(ui, 9, Color(0.7, 1, 0.7), Vector2(420, 360 - BAR_HEIGHT - 16), Vector2(214, 14))
	_notice.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	var help := _label(ui, 7, Color(1, 1, 1, 0.55), Vector2(6, 4), Vector2(400, 12))
	help.text = "Esq: interagir   Dir: olhar   J: diário   F1: áreas   Esc: voltar"
	_debug_label = _label(ui, 8, Color(1, 0.5, 1), Vector2(6, 16), Vector2(400, 12))
	_debug_label.text = "DEBUG: áreas clicáveis e chão (F1 desliga)"
	_debug_label.visible = false
	_fly_layer = Node2D.new()
	ui.add_child(_fly_layer)
	journal = JournalPanel.new()
	journal.position = Vector2(140, 40)
	journal.size = Vector2(360, 250)
	ui.add_child(journal)
	_ending = Panel.new()
	_ending.position = Vector2(150, 90)
	_ending.size = Vector2(340, 150)
	_ending.visible = false
	ui.add_child(_ending)
	_fade = ColorRect.new()
	_fade.color = Color(0, 0, 0, 0)
	_fade.size = Vector2(640, 360)
	_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.add_child(_fade)

	var top := CanvasLayer.new()
	top.layer = 20
	add_child(top)
	cursor = AdventureCursor.new()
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
	ls.outline_color = Color(0, 0, 0, 0.8)
	l.label_settings = ls
	l.position = pos
	l.size = size
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(l)
	return l


func _refresh_bar() -> void:
	var shown: Array[ItemData] = []
	for it in state.items:
		if not it in _flying:
			shown.append(it)
	bar.items = shown
	if selected and not state.has_item(selected):
		select_item(null)


func _refresh_room() -> void:
	if room:
		room.refresh(state.flags)
	if closeup:
		closeup.refresh(state.flags)


# --- Salas ---

func _load_room(path: String, entry: String) -> void:
	if room:
		room.queue_free()
		room = null
	var scene := load(path) as PackedScene
	if not scene:
		push_error("Sala não encontrada: " + path)
		return
	room = scene.instantiate() as Room
	_room_holder.add_child(room)
	room.action_requested.connect(_on_action_requested)
	room.refresh(state.flags)
	room.set_debug(debug)
	state.room = path
	state.entry = entry
	if character:
		character.walk_area = room.walk_area
		character.far_y = room.far_y
		character.near_y = room.near_y
		character.far_scale = room.far_scale
		character.near_scale = room.near_scale
		character.visible = room.walk_area != null
		character.place(room.entry_point(entry))
	_show_title(room.room_name)
	state.save()
	room_changed.emit(room)


func change_room(path: String, entry: String) -> void:
	if busy:
		return
	busy = true
	close_closeup()
	_cancel_walk()
	var tw := create_tween()
	tw.tween_property(_fade, "color:a", 1.0, fade_time)
	await tw.finished
	_load_room(path, entry)
	tw = create_tween()
	tw.tween_property(_fade, "color:a", 0.0, fade_time)
	await tw.finished
	busy = false


func open_closeup(path: String) -> void:
	if closeup:
		closeup.queue_free()
	var scene := load(path) as PackedScene
	if not scene:
		push_error("Close não encontrado: " + path)
		return
	closeup = scene.instantiate() as Room
	_closeup_holder.add_child(closeup)
	closeup.action_requested.connect(_on_action_requested)
	closeup.refresh(state.flags)
	closeup.set_debug(debug)
	_closeup_layer.visible = true
	_cancel_walk()
	_set_hover(null)


func close_closeup() -> void:
	if not closeup:
		return
	closeup.queue_free()
	closeup = null
	_closeup_layer.visible = false
	_set_hover(null)


func _show_title(text: String) -> void:
	_title.text = text
	_title.modulate.a = 1.0
	var tw := _title.create_tween()
	tw.tween_interval(1.5)
	tw.tween_property(_title, "modulate:a", 0.0, 0.6)


# --- Entrada ---

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("debug_areas"):
		set_debug(not debug)
		return
	if event.is_action_pressed("journal"):
		toggle_journal()
		return
	if event.is_action_pressed("back"):
		_on_back()
		return
	if _ending.visible or journal.visible:
		return
	if event is InputEventMouseMotion:
		_update_hover(event.position)
	var mb := event as InputEventMouseButton
	if mb and mb.pressed:
		if mb.button_index == MOUSE_BUTTON_LEFT:
			click(mb.position, false)
		elif mb.button_index == MOUSE_BUTTON_RIGHT:
			click(mb.position, true)


func _process(_delta: float) -> void:
	# Mantém o cursor certo também em cima da barra.
	if bar.hovered >= 0 and bar.hovered < bar.items.size():
		cursor.mode = AdventureCursor.Mode.POINT
		var it := bar.items[bar.hovered]
		cursor.label = ("Juntar %s com %s" % [selected.display_name, it.display_name]) if selected and selected != it else it.display_name
	elif bar.get_global_rect().has_point(get_viewport().get_mouse_position()):
		cursor.mode = AdventureCursor.Mode.POINT
		cursor.label = ""
	elif busy:
		cursor.mode = AdventureCursor.Mode.WAIT


func _on_back() -> void:
	if journal.visible:
		journal.close()
	elif closeup:
		close_closeup()
	elif selected:
		select_item(null)
	elif menu_scene != "":
		state.save()
		get_tree().change_scene_to_file(menu_scene)


func set_debug(on: bool) -> void:
	debug = on
	_debug_label.visible = on
	if room:
		room.set_debug(on)
	if closeup:
		closeup.set_debug(on)


func toggle_journal() -> void:
	if journal.visible:
		journal.close()
	else:
		journal.open(state.journal)


## Onde os cliques valem agora: o close aberto ou a sala.
func active_room() -> Room:
	return closeup if closeup else room


func _update_hover(p: Vector2) -> void:
	if busy or p.y > 360 - BAR_HEIGHT:
		_set_hover(null)
		return
	var r := active_room()
	_set_hover(r.hotspot_at(p) if r else null)


func _set_hover(h: Hotspot) -> void:
	if _hover and is_instance_valid(_hover) and _hover != h:
		_hover.hovered = false
	_hover = h
	if h:
		h.hovered = true
		var verb := h.data.verb if h.data else ObjectData.Verb.LOOK
		cursor.mode = AdventureCursor.mode_for(verb)
		if verb == ObjectData.Verb.EXIT:
			cursor.exit_dir = _exit_direction(h)
		cursor.label = ("Usar %s em %s" % [selected.display_name, h.display_name()]) if selected else h.display_name()
	else:
		cursor.mode = AdventureCursor.Mode.POINT
		cursor.label = ""


## Saída na borda esquerda aponta para a esquerda, etc.
func _exit_direction(h: Hotspot) -> Vector2:
	var c := h.center()
	if c.x < 80:
		return Vector2.LEFT
	if c.x > 560:
		return Vector2.RIGHT
	if c.y > 250:
		return Vector2.DOWN
	return Vector2.UP


## Clique na tela (também usado pelo teste). right = olhar.
func click(p: Vector2, right: bool) -> void:
	if busy or _ending.visible:
		return
	var r := active_room()
	if not r:
		return
	if r.handle_click(p, right):
		return
	var h := r.hotspot_at(p)
	if right:
		if selected:
			select_item(null)
		elif h:
			_cancel_walk()
			look(h)
		return
	if not h:
		if selected and closeup:
			select_item(null)
		elif character and character.visible and not closeup:
			_cancel_walk()
			character.walk_to(p)
		return
	var item := selected
	var todo := func() -> void:
		if item:
			use_item(item, h)
		else:
			interact(h)
	var walk := character != null and character.visible and closeup == null and (h.data == null or h.data.walk_to)
	if walk:
		_cancel_walk()
		_pending = todo
		character.walk_to(h.walk_target())
	else:
		todo.call()


func _on_arrived() -> void:
	if _pending.is_valid():
		var f := _pending
		_pending = Callable()
		f.call()


func _cancel_walk() -> void:
	_pending = Callable()
	if character:
		character.stop()


# --- Interações ---

func look(h: Hotspot) -> void:
	if not h.data:
		return
	var a := ActionData.pick(h.data.on_look, state.flags)
	if a:
		run(a, h.center())
	else:
		say(h.data.description if h.data.description != "" else "Nada de especial.")


func interact(h: Hotspot) -> void:
	if not h.data:
		return
	var a := ActionData.pick(h.data.on_interact, state.flags)
	if a:
		run(a, h.center())
	else:
		look(h)


func use_item(item: ItemData, h: Hotspot) -> void:
	select_item(null)
	if not h.data:
		return
	var a := h.data.use_for(item, state.flags)
	if a:
		run(a, h.center(), item)
	else:
		say(h.data.wrong_item_text)


## Roda uma ação. at: de onde o item voa. item: o item usado (se houver).
func run(a: ActionData, at: Vector2 = Vector2(320, 180), item: ItemData = null) -> void:
	if a.text != "":
		say(a.text)
	for f in a.set_flags:
		state.set_flag(f)
	for f in a.clear_flags:
		state.set_flag(f, false)
	if a.consume_item and item:
		state.remove_item(item)
	if a.give_item and not state.has_item(a.give_item):
		_fly_item(a.give_item, at)
		state.add_item(a.give_item)
	if a.journal != "" and state.add_clue(a.journal):
		_notify("Pista anotada no diário")
	if a.close_closeup:
		close_closeup()
	if a.closeup != "":
		open_closeup(a.closeup)
	state.save()
	if a.ending != "":
		_end(a.ending)
	elif a.go_to_room != "":
		change_room(a.go_to_room, a.entry)


func _on_action_requested(a: ActionData, at: Vector2) -> void:
	run(a, at)


func say(text: String) -> void:
	say_box.say(text)


func _notify(text: String) -> void:
	_notice.text = text
	_notice.modulate.a = 1.0
	var tw := _notice.create_tween()
	tw.tween_interval(1.8)
	tw.tween_property(_notice, "modulate:a", 0.0, 0.5)


# --- Inventário ---

func select_item(it: ItemData) -> void:
	selected = it
	bar.selected = it
	cursor.item = it
	if _hover:
		_set_hover(_hover)


func _on_item_clicked(it: ItemData, right: bool) -> void:
	if busy:
		return
	if right:
		if it == null or (selected and selected != it):
			select_item(null)
		if it:
			look_item(it)
		return
	if selected == null:
		select_item(it)
	elif selected == it:
		select_item(null)
	else:
		combine(selected, it)


func look_item(it: ItemData) -> void:
	if it.on_look and it.on_look.allowed(state.flags):
		run(it.on_look, bar.slot_center(maxi(bar.items.find(it), 0)))
	else:
		say(it.description if it.description != "" else it.display_name)


## Junta dois itens. Devolve true se havia receita.
func combine(a: ItemData, b: ItemData) -> bool:
	select_item(null)
	for r in recipes:
		if r and r.matches(a, b):
			var at := bar.slot_center(maxi(bar.items.find(b), 0))
			state.remove_item(a)
			state.remove_item(b)
			_fly_item(r.result, at + Vector2(0, -40))
			state.add_item(r.result)
			say(r.text if r.text != "" else "Você conseguiu: %s." % r.result.display_name)
			state.save()
			return true
	say(wrong_combine_text)
	return false


## O item voa de at até o espaço dele na barra.
func _fly_item(it: ItemData, at: Vector2) -> void:
	_flying.append(it)
	var icon := ItemIcon.new()
	icon.item = it
	icon.size = 28.0
	icon.position = at
	_fly_layer.add_child(icon)
	var target := bar.slot_center(bar.items.size())
	var mid := (at + target) / 2.0 + Vector2(0, -60)
	var tw := icon.create_tween()
	tw.tween_property(icon, "scale", Vector2.ONE * 1.4, 0.15)
	tw.tween_method(func(t: float) -> void:
		# Curva em arco (Bezier com um ponto no meio, acima).
		icon.position = at.lerp(mid, t).lerp(mid.lerp(target, t), t), 0.0, 1.0, 0.55) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.parallel().tween_property(icon, "scale", Vector2.ONE, 0.55)
	tw.tween_callback(func() -> void:
		_flying.erase(it)
		icon.queue_free()
		_refresh_bar())


# --- Fim ---

func _end(text: String) -> void:
	_cancel_walk()
	close_closeup()
	state.delete_save()
	_ending.visible = true
	for c in _ending.get_children():
		c.queue_free()
	var l := _label(_ending, 12, Color(1, 0.95, 0.7), Vector2(14, 14), Vector2(312, 90))
	l.text = text
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	if menu_scene != "":
		var b := _button(_ending, "Voltar ao menu", Vector2(115, 112), Vector2(110, 24))
		b.pressed.connect(func() -> void: get_tree().change_scene_to_file(menu_scene))
	ended.emit(text)
