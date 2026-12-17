extends Node2D
## Demo de NPC num mapa visto de cima: chegue perto e aperte E para conversar.
## A fala muda na segunda vez (visits no JSON). O progresso fica salvo.

@export_file("*.json") var dialogue_path: String = "res://data/dialogues/npc.json"
@export var player_character: CharacterData
@export var zilda_character: CharacterData
@export var tito_character: CharacterData
@export var speed: float = 220.0
@export var save_path: String = "user://npc_state.cfg"
@export_file("*.tscn") var menu_scene: String = "res://menu/main_menu.tscn"

var runner: DialogueRunner
var bubble: SpeechBubble
var history: HistoryPanel
var debug: DebugVars
var player: CharacterBody2D
var player_view: MapCharacter
var gate: StaticBody2D
var talking: bool = false

var _items_label: Label
var _cooldown: float = 0.0
var _gate_view: Polygon2D


func _ready() -> void:
	Settings.load_settings()
	_build_map()
	runner = DialogueRunner.new()
	runner.characters.assign([player_character, zilda_character, tito_character])
	runner.event_triggered.connect(_on_event)
	runner.ended.connect(_on_dialogue_ended)
	runner.state.load_file(save_path)
	add_child(runner)
	var ui := CanvasLayer.new()
	ui.layer = 10
	add_child(ui)
	bubble = SpeechBubble.new()
	bubble.runner = runner
	bubble.history_requested.connect(func() -> void: history.toggle(runner.state.history))
	ui.add_child(bubble)
	var hint := Label.new()
	hint.text = "NPC_HINT"
	hint.position = Vector2(12, 690)
	hint.add_theme_font_size_override("font_size", 14)
	hint.add_theme_constant_override("outline_size", 4)
	hint.add_theme_color_override("font_outline_color", Color.BLACK)
	ui.add_child(hint)
	_items_label = Label.new()
	_items_label.position = Vector2(900, 10)
	_items_label.size = Vector2(370, 24)
	_items_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_items_label.add_theme_font_size_override("font_size", 18)
	_items_label.add_theme_constant_override("outline_size", 4)
	_items_label.add_theme_color_override("font_outline_color", Color.BLACK)
	ui.add_child(_items_label)
	history = HistoryPanel.new()
	add_child(history)
	debug = DebugVars.new()
	add_child(debug)
	debug.state = runner.state
	runner.state.changed.connect(_refresh_items)
	_refresh_items()
	if runner.state.has("portao_aberto"):
		_open_gate(false)
	# Quem fala ganha o balão em cima da cabeça.
	bubble.speakers = {"voce": player_view}


# --- Mapa ---

func _build_map() -> void:
	var grass := ColorRect.new()
	grass.color = Color(0.35, 0.55, 0.32)
	grass.size = Vector2(1280, 720)
	add_child(grass)
	_poly(_rect(0, 330, 1280, 60), Color(0.65, 0.55, 0.4))  # caminho
	_poly(_rect(980, 0, 300, 720), Color(0.3, 0.48, 0.3))  # outro lado
	# Bordas.
	_wall(_rect(-40, -40, 1360, 40))
	_wall(_rect(-40, 720, 1360, 40))
	_wall(_rect(-40, 0, 40, 720))
	_wall(_rect(1280, 0, 40, 720))
	# Casas.
	_house(Vector2(110, 90), Color(0.75, 0.45, 0.35))
	_house(Vector2(560, 470), Color(0.45, 0.55, 0.75))
	# Árvores.
	for p in [Vector2(80, 520), Vector2(180, 610), Vector2(760, 150), Vector2(840, 600), Vector2(1150, 120), Vector2(1180, 600)]:
		_tree(p)
	# Cerca com portão.
	_wall(_rect(970, 0, 20, 320), Color(0.5, 0.35, 0.2))
	_wall(_rect(970, 400, 20, 320), Color(0.5, 0.35, 0.2))
	gate = StaticBody2D.new()
	var gs := CollisionShape2D.new()
	var gr := RectangleShape2D.new()
	gr.size = Vector2(20, 80)
	gs.shape = gr
	gs.position = Vector2(980, 360)
	gate.add_child(gs)
	add_child(gate)
	_gate_view = _poly(_rect(970, 320, 20, 80), Color(0.75, 0.55, 0.25))
	# Jogador.
	player = CharacterBody2D.new()
	player.add_to_group("player")
	player.collision_layer = 1 << 1
	player.collision_mask = 1
	player.position = Vector2(200, 360)
	var ps := CollisionShape2D.new()
	var pc := CircleShape2D.new()
	pc.radius = 14
	ps.shape = pc
	player.add_child(ps)
	player_view = MapCharacter.new()
	player_view.character = player_character
	player.add_child(player_view)
	add_child(player)
	# NPCs.
	_npc(zilda_character, Vector2(380, 270), "zilda")
	_npc(tito_character, Vector2(920, 300), "tito")
	var sign := _talkable(Vector2(1120, 300), "placa", null)
	_poly(_rect(1105, 270, 30, 22), Color(0.6, 0.45, 0.25))
	_poly(_rect(1117, 292, 6, 20), Color(0.4, 0.28, 0.15))
	sign.prompt_offset = 40


func _npc(ch: CharacterData, pos: Vector2, node: String) -> void:
	var body := StaticBody2D.new()
	body.position = pos
	var s := CollisionShape2D.new()
	var c := CircleShape2D.new()
	c.radius = 16
	s.shape = c
	body.add_child(s)
	var view := MapCharacter.new()
	view.character = ch
	body.add_child(view)
	add_child(body)
	_talkable(pos, node, view)


func _talkable(pos: Vector2, node: String, speaker: Node2D) -> Talkable:
	var t := Talkable.new()
	t.position = pos
	t.start_node = node
	t.talk_requested.connect(_talk.bind(speaker))
	add_child(t)
	return t


func _talk(t: Talkable, speaker: Node2D) -> void:
	if talking or _cooldown > 0.0 or history.visible:
		return
	talking = true
	player_view.walking = false
	bubble.default_target = speaker if speaker else t
	if speaker and speaker is MapCharacter:
		bubble.speakers[String((speaker as MapCharacter).character.id)] = speaker
	runner.start(dialogue_path, t.start_node)


func _on_dialogue_ended() -> void:
	talking = false
	_cooldown = 0.25
	runner.state.save(save_path)


func _on_event(event_name: String, args: Array) -> void:
	match event_name:
		"give_item":
			var items: Array = runner.state.get_var("itens", [])
			items.append(str(args[0]))
			runner.state.set_var("itens", items)
		"play_sound":
			Sfx.play(str(args[0]))
		"open_gate":
			_open_gate(true)
		"change_scene":
			runner.state.save(save_path)
			get_tree().change_scene_to_file.call_deferred(str(args[0]))


func _open_gate(animate: bool) -> void:
	gate.process_mode = Node.PROCESS_MODE_DISABLED
	(gate.get_child(0) as CollisionShape2D).set_deferred("disabled", true)
	if animate:
		var tw := create_tween()
		tw.tween_property(_gate_view, "position:y", -76.0, 0.5)
	else:
		_gate_view.position.y = -76.0


func _refresh_items() -> void:
	var items: Array = runner.state.get_var("itens", [])
	var names := []
	for i in items:
		names.append(tr("ITEM_" + str(i).to_upper()))
	_items_label.text = "%s: %s" % [tr("NPC_ITEMS"), ", ".join(names) if not names.is_empty() else tr("NPC_NONE")]


func _physics_process(delta: float) -> void:
	_cooldown = maxf(0.0, _cooldown - delta)
	if talking or history.visible:
		player.velocity = Vector2.ZERO
		return
	var dir := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	player.velocity = dir * speed
	player.move_and_slide()
	player_view.walking = dir != Vector2.ZERO


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("cancel") and not talking and not history.visible:
		runner.state.save(save_path)
		get_tree().change_scene_to_file(menu_scene)
	elif event.is_action_pressed("history") and not talking:
		history.toggle(runner.state.history)


# --- Ajudantes de desenho ---

func _rect(x: float, y: float, w: float, h: float) -> PackedVector2Array:
	return PackedVector2Array([Vector2(x, y), Vector2(x + w, y), Vector2(x + w, y + h), Vector2(x, y + h)])


func _poly(pts: PackedVector2Array, color: Color) -> Polygon2D:
	var p := Polygon2D.new()
	p.polygon = pts
	p.color = color
	add_child(p)
	return p


func _wall(pts: PackedVector2Array, color: Color = Color(0, 0, 0, 0)) -> void:
	var b := StaticBody2D.new()
	var s := CollisionPolygon2D.new()
	s.polygon = pts
	b.add_child(s)
	add_child(b)
	if color.a > 0.0:
		_poly(pts, color)


func _house(pos: Vector2, roof: Color) -> void:
	_wall(_rect(pos.x, pos.y + 40, 200, 110), Color(0.85, 0.8, 0.7))
	_poly(PackedVector2Array([pos + Vector2(-15, 45), pos + Vector2(100, -20), pos + Vector2(215, 45)]), roof)
	_poly(_rect(pos.x + 85, pos.y + 100, 30, 50), Color(0.45, 0.3, 0.2))


func _tree(pos: Vector2) -> void:
	var b := StaticBody2D.new()
	b.position = pos
	var s := CollisionShape2D.new()
	var c := CircleShape2D.new()
	c.radius = 22
	s.shape = c
	b.add_child(s)
	add_child(b)
	var leaves := Polygon2D.new()
	var pts := PackedVector2Array()
	for i in 12:
		var a := TAU * i / 12.0
		pts.append(Vector2(cos(a), sin(a)) * (34.0 + (4.0 if i % 2 == 0 else 0.0)))
	leaves.polygon = pts
	leaves.color = Color(0.2, 0.42, 0.22)
	b.add_child(leaves)
