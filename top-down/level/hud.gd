class_name Hud
extends CanvasLayer
## HUD da fase de teste: corações, moedas, chaves, nome da sala, controles,
## lista de liga/desliga e caixa de diálogo (pausa o jogo enquanto aberta).
## Também: barra de stamina, status do jogador, habilidades e barra do chefe.

signal dialog_closed

const CONTROLS := "Mover: WASD   Atacar: J (3x = combo)   Esquivar: Espaço   Bloquear: Q   Interagir: E   Liga/desliga: 1 a 0"
const CONTROLS_2 := "Habilidades: R F G   Correr: Shift   Agachar: Ctrl/V   Jogar pedra: T   Menu: Esc"

var _health: int = 5
var _max_health: int = 5
var _coins: int = 0
var _keys: int = 0
var _dialog_open: bool = false

var _top: Control
var _title: Label
var _toggles: Label
var _dialog: ColorRect
var _dialog_text: Label
var _message: Label
var _title_tween: Tween
var _message_tween: Tween
var _player: Player
var _bars: Control
var _skill_bar: SkillBar
var _boss: Node
var _boss_bar: Control
## Canto da direita, abaixo da lista: a masmorra põe o minimapa aqui.
var side_slot: Control


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)

	_top = Control.new()
	_top.position = Vector2(6, 5)
	_top.size = Vector2(200, 30)
	_top.draw.connect(_draw_top)
	root.add_child(_top)

	_title = _label(root, 14, Color(1, 0.95, 0.75))
	_title.position = Vector2(160, 4)
	_title.size = Vector2(320, 18)
	_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

	_toggles = _label(root, 8, Color(0.85, 0.9, 1))
	_toggles.position = Vector2(548, 4)
	_toggles.size = Vector2(90, 120)

	var controls := _label(root, 8, Color(0.9, 0.9, 0.9))
	controls.text = CONTROLS
	controls.position = Vector2(0, 347)
	controls.size = Vector2(640, 12)
	controls.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var controls_2 := _label(root, 8, Color(0.8, 0.85, 0.9))
	controls_2.text = CONTROLS_2
	controls_2.position = Vector2(0, 337)
	controls_2.size = Vector2(640, 12)
	controls_2.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

	# Stamina e status embaixo dos corações.
	_bars = Control.new()
	_bars.position = Vector2(6, 34)
	_bars.size = Vector2(120, 24)
	_bars.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_bars.draw.connect(_draw_bars)
	root.add_child(_bars)

	_skill_bar = SkillBar.new()
	_skill_bar.position = Vector2(8, 300)
	_skill_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(_skill_bar)

	_boss_bar = Control.new()
	_boss_bar.position = Vector2(170, 314)
	_boss_bar.size = Vector2(300, 18)
	_boss_bar.visible = false
	_boss_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_boss_bar.draw.connect(_draw_boss)
	root.add_child(_boss_bar)

	side_slot = Control.new()
	side_slot.position = Vector2(548, 160)
	side_slot.size = Vector2(88, 90)
	side_slot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(side_slot)

	_message = _label(root, 12, Color(1, 0.6, 0.6))
	_message.position = Vector2(0, 150)
	_message.size = Vector2(640, 20)
	_message.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_message.visible = false

	_dialog = ColorRect.new()
	_dialog.color = Color(0.06, 0.06, 0.1, 0.92)
	_dialog.position = Vector2(110, 262)
	_dialog.size = Vector2(420, 78)
	_dialog.visible = false
	root.add_child(_dialog)
	var border := ReferenceRect.new()
	border.border_color = Color(1, 0.9, 0.6)
	border.editor_only = false
	border.set_anchors_preset(Control.PRESET_FULL_RECT)
	_dialog.add_child(border)
	_dialog_text = _label(_dialog, 8, Color.WHITE)
	_dialog_text.position = Vector2(8, 6)
	_dialog_text.size = Vector2(404, 58)
	_dialog_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var hint := _label(_dialog, 8, Color(1, 0.9, 0.5))
	hint.text = "E: fechar"
	hint.position = Vector2(360, 64)
	hint.size = Vector2(56, 12)
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT


func _label(parent: Node, font_size: int, color: Color) -> Label:
	var l := Label.new()
	var ls := LabelSettings.new()
	ls.font_size = font_size
	ls.font_color = color
	ls.outline_size = 4
	ls.outline_color = Color(0, 0, 0, 0.9)
	l.label_settings = ls
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(l)
	return l


## Liga stamina, status e habilidades do jogador.
func bind_player(p: Player) -> void:
	_player = p
	_skill_bar.setup(p.skills, ["R", "F", "G"] as Array[String])


## Mostra a barra do chefe (lê health_changed e display_name).
func show_boss(boss: Node) -> void:
	_boss = boss
	_boss_bar.visible = true
	if not boss.is_connected("health_changed", _on_boss_health):
		boss.connect("health_changed", _on_boss_health)
	_boss_bar.queue_redraw()


func hide_boss() -> void:
	_boss = null
	_boss_bar.visible = false


func _on_boss_health(_c: int, _m: int) -> void:
	_boss_bar.queue_redraw()


func _process(_delta: float) -> void:
	if _player:
		_bars.queue_redraw()
	if _boss and not is_instance_valid(_boss):
		hide_boss()


func set_health(current: int, maximum: int) -> void:
	_health = current
	_max_health = maximum
	_top.queue_redraw()


func set_inventory(coins: int, keys: int) -> void:
	_coins = coins
	_keys = keys
	_top.queue_redraw()


func set_room(title: String) -> void:
	_title.text = title
	if _title_tween:
		_title_tween.kill()
	_title.scale = Vector2(1.15, 1.15)
	_title.pivot_offset = _title.size / 2.0
	_title_tween = create_tween()
	_title_tween.tween_property(_title, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_BACK)


func set_toggles(text: String) -> void:
	_toggles.text = text


## Mensagem rápida no meio da tela.
func flash_message(text: String, time: float = 1.5) -> void:
	_message.text = text
	_message.visible = true
	_message.modulate.a = 1.0
	if _message_tween:
		_message_tween.kill()
	_message_tween = create_tween()
	_message_tween.tween_interval(time)
	_message_tween.tween_property(_message, "modulate:a", 0.0, 0.3)
	_message_tween.tween_callback(_message.hide)


## Mostra o texto e pausa o jogo até apertar interagir/atacar.
func show_dialog(text: String) -> void:
	_dialog_text.text = text
	_dialog.visible = true
	_dialog_open = true
	get_tree().paused = true


func is_dialog_open() -> bool:
	return _dialog_open


func _unhandled_input(event: InputEvent) -> void:
	if not _dialog_open or event.is_echo():
		return
	if event.is_action_pressed("interact") or event.is_action_pressed("attack") or event.is_action_pressed("dodge"):
		get_viewport().set_input_as_handled()
		_dialog.visible = false
		# Espera um pouco para o mesmo aperto não reabrir a placa.
		await get_tree().create_timer(0.08, true).timeout
		_dialog_open = false
		get_tree().paused = false
		dialog_closed.emit()


func _draw_top() -> void:
	for i in _max_health:
		var at := Vector2(6 + i * 12, 6)
		_top.draw_colored_polygon(ItemIcon.heart_points(at, 1.05), Color(0, 0, 0, 0.8))
		var col := Color(0.95, 0.25, 0.3) if i < _health else Color(0.3, 0.2, 0.25)
		_top.draw_colored_polygon(ItemIcon.heart_points(at, 0.8), col)
	var font := ThemeDB.fallback_font
	ItemIcon.draw_icon(_top, ItemData.Kind.COIN, Color(1, 0.84, 0.3), Vector2(6, 21))
	_top.draw_string_outline(font, Vector2(14, 24), "x%d" % _coins, HORIZONTAL_ALIGNMENT_LEFT, -1, 8, 3, Color.BLACK)
	_top.draw_string(font, Vector2(14, 24), "x%d" % _coins, HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color.WHITE)
	ItemIcon.draw_icon(_top, ItemData.Kind.KEY, Color(0.95, 0.8, 0.35), Vector2(42, 21))
	_top.draw_string_outline(font, Vector2(50, 24), "x%d" % _keys, HORIZONTAL_ALIGNMENT_LEFT, -1, 8, 3, Color.BLACK)
	_top.draw_string(font, Vector2(50, 24), "x%d" % _keys, HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color.WHITE)


func _draw_bars() -> void:
	if not is_instance_valid(_player):
		return
	# Stamina: verde; pisca vermelho quando quase vazia.
	var r := _player.stamina.ratio()
	var w := 60.0
	_bars.draw_rect(Rect2(0, 0, w + 2, 6), Color(0, 0, 0, 0.8))
	var col := Color(0.4, 0.9, 0.45) if r > 0.25 else Color(0.95, 0.4, 0.3)
	_bars.draw_rect(Rect2(1, 1, w * r, 4), col)
	var font := ThemeDB.fallback_font
	_bars.draw_string_outline(font, Vector2(w + 5, 6), "stamina", HORIZONTAL_ALIGNMENT_LEFT, -1, 8, 3, Color.BLACK)
	_bars.draw_string(font, Vector2(w + 5, 6), "stamina", HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color(0.8, 1, 0.8))
	# Ícones de status do jogador.
	var x := 5.0
	for e in _player.status.active_effects():
		StatusEffects.draw_icon(_bars, e, Vector2(x, 15))
		x += 12.0


func _draw_boss() -> void:
	if not is_instance_valid(_boss):
		return
	var h: Health = _boss.get("health")
	var font := ThemeDB.fallback_font
	var name_text: String = _boss.get("display_name")
	var phase: int = _boss.get("phase")
	var title := "%s  (fase %d)" % [name_text, phase + 1]
	_bars_text(_boss_bar, Vector2(0, 7), title, Color(1, 0.85, 0.85), font)
	_boss_bar.draw_rect(Rect2(0, 10, 300, 7), Color(0, 0, 0, 0.85))
	var k := float(h.current) / float(h.max_health)
	_boss_bar.draw_rect(Rect2(1, 11, 298 * k, 5), Color(0.9, 0.2, 0.3))
	# marcas onde a fase muda
	for at: float in _boss.get("phase_at"):
		_boss_bar.draw_rect(Rect2(1 + 298 * at, 10, 1, 7), Color(1, 1, 1, 0.7))


func _bars_text(ci: CanvasItem, at: Vector2, text: String, col: Color, font: Font) -> void:
	ci.draw_string_outline(font, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, 8, 3, Color.BLACK)
	ci.draw_string(font, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, 8, col)
