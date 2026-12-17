class_name Hud
extends CanvasLayer
## HUD da arena: vida, moedas, onda, inimigos restantes, contagem regressiva,
## armas e munição, power-ups, controles, painel de debug e fim de jogo.

## Debug: pediu para ir para a onda n.
signal debug_jump(wave: int)
signal restart_requested

const CONTROLS := "WASD: mover   Mouse/analógico dir.: mirar   Clique/RT: atirar   Espaço/Botão dir.: dash   R: recarregar   1-4/roda/Q-E: arma   F1: pular onda"

var _health: int = 5
var _max_health: int = 5
var _coins: int = 0
var _weapons: Array[WeaponData] = []
var _weapon_index: int = 0
var _ammo: int = 0
var _magazine: int = 0
var _ammo_enabled: bool = true
var _reload: float = 0.0
var _debug_wave: int = 1
var _game_over: bool = false

var _top: Control
var _bottom: Control
var _wave: Label
var _remaining: Label
var _countdown: Label
var _message: Label
var _powerups: Label
var _debug: ColorRect
var _debug_label: Label
var _over: ColorRect
var _over_label: Label
var _message_tween: Tween

@onready var upgrade_menu: UpgradeMenu = $UpgradeMenu


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)
	move_child(root, 0)  # o menu de melhorias fica por cima

	_top = Control.new()
	_top.position = Vector2(6, 5)
	_top.size = Vector2(200, 30)
	_top.draw.connect(_draw_top)
	root.add_child(_top)

	_bottom = Control.new()
	_bottom.position = Vector2(6, 300)
	_bottom.size = Vector2(300, 46)
	_bottom.draw.connect(_draw_bottom)
	root.add_child(_bottom)

	_wave = _label(root, 14, Color(1, 0.95, 0.7), Vector2(220, 3), Vector2(200, 18))
	_remaining = _label(root, 8, Color(0.9, 0.9, 1), Vector2(220, 21), Vector2(200, 12))
	_countdown = _label(root, 20, Color(1, 0.9, 0.5), Vector2(0, 120), Vector2(640, 30))
	_message = _label(root, 14, Color(0.6, 1, 0.7), Vector2(0, 90), Vector2(640, 20))
	_message.visible = false
	_powerups = _label(root, 8, Color(1, 1, 1), Vector2(520, 5), Vector2(114, 40))
	_powerups.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	var controls := _label(root, 8, Color(0.85, 0.85, 0.85), Vector2(0, 348), Vector2(640, 12))
	controls.text = CONTROLS

	_debug = _panel(root, Vector2(200, 140), Vector2(240, 70))
	_debug_label = _label(_debug, 10, Color.WHITE, Vector2(0, 8), Vector2(240, 60))
	_over = _panel(root, Vector2(170, 120), Vector2(300, 90))
	_over_label = _label(_over, 12, Color(1, 0.6, 0.6), Vector2(0, 12), Vector2(300, 70))


func _label(parent: Node, size: int, color: Color, pos: Vector2, box: Vector2) -> Label:
	var l := Label.new()
	var ls := LabelSettings.new()
	ls.font_size = size
	ls.font_color = color
	ls.outline_size = 4
	ls.outline_color = Color(0, 0, 0, 0.9)
	l.label_settings = ls
	l.position = pos
	l.size = box
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(l)
	return l


func _panel(parent: Node, pos: Vector2, box: Vector2) -> ColorRect:
	var p := ColorRect.new()
	p.color = Color(0.05, 0.05, 0.1, 0.92)
	p.position = pos
	p.size = box
	p.visible = false
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var border := ReferenceRect.new()
	border.border_color = Color(1, 0.9, 0.6)
	border.editor_only = false
	border.set_anchors_preset(Control.PRESET_FULL_RECT)
	p.add_child(border)
	parent.add_child(p)
	return p


# --- Atualizações ---

func set_health(current: int, maximum: int) -> void:
	_health = current
	_max_health = maximum
	_top.queue_redraw()


func set_coins(coins: int) -> void:
	_coins = coins
	_top.queue_redraw()


func set_wave(n: int) -> void:
	_wave.text = "Onda %d" % n


func set_remaining(n: int) -> void:
	_remaining.text = "Inimigos: %d" % n if n > 0 else ""


func show_countdown(wave: int, seconds: int) -> void:
	_countdown.visible = true
	_countdown.text = "Onda %d em %d" % [wave, seconds]


func hide_countdown() -> void:
	_countdown.visible = false


func flash_message(text: String, time: float = 1.2) -> void:
	_message.text = text
	_message.visible = true
	_message.modulate.a = 1.0
	if _message_tween:
		_message_tween.kill()
	_message_tween = create_tween()
	_message_tween.tween_interval(time)
	_message_tween.tween_property(_message, "modulate:a", 0.0, 0.3)
	_message_tween.tween_callback(_message.hide)


func set_weapons(weapons: Array[WeaponData], index: int) -> void:
	_weapons = weapons
	_weapon_index = index
	_bottom.queue_redraw()


func set_ammo(ammo: int, magazine: int, reload_progress: float, enabled: bool) -> void:
	if ammo == _ammo and magazine == _magazine and is_equal_approx(reload_progress, _reload) and enabled == _ammo_enabled:
		return
	_ammo = ammo
	_magazine = magazine
	_reload = reload_progress
	_ammo_enabled = enabled
	_bottom.queue_redraw()


func set_powerups(powerups: Dictionary) -> void:
	var lines := PackedStringArray()
	var names := {"speed": "Velocidade", "triple": "Tiro triplo"}
	for k: String in powerups:
		lines.append("%s %.1fs" % [names.get(k, k), powerups[k]])
	_powerups.text = "\n".join(lines)


func show_game_over(wave: int, coins: int) -> void:
	_game_over = true
	_over.visible = true
	_over_label.text = "Você caiu na onda %d\nMoedas: %d\n\nEnter / A: recomeçar" % [wave, coins]
	get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


# --- Debug e fim de jogo ---

func _unhandled_input(event: InputEvent) -> void:
	if _game_over:
		if event.is_action_pressed("ui_accept"):
			get_viewport().set_input_as_handled()
			get_tree().paused = false
			restart_requested.emit()
		return
	if upgrade_menu.visible:
		return
	if event.is_action_pressed("debug_waves"):
		get_viewport().set_input_as_handled()
		_debug.visible = not _debug.visible
		get_tree().paused = _debug.visible
		_refresh_debug()
		return
	if not _debug.visible:
		return
	if event.is_action_pressed("ui_left") or event.is_action_pressed("ui_down"):
		_debug_wave = maxi(1, _debug_wave - 1)
	elif event.is_action_pressed("ui_right") or event.is_action_pressed("ui_up"):
		_debug_wave = mini(99, _debug_wave + 1)
	elif event.is_action_pressed("ui_accept"):
		_debug.visible = false
		get_tree().paused = false
		debug_jump.emit(_debug_wave)
	else:
		return
	get_viewport().set_input_as_handled()
	_refresh_debug()


func _refresh_debug() -> void:
	_debug_label.text = "DEBUG: pular para a onda\n< %d >\n←/→ escolhe   Enter vai   F1 fecha" % _debug_wave


func is_debug_open() -> bool:
	return _debug.visible


# --- Desenho ---

func _draw_top() -> void:
	for i in _max_health:
		var at := Vector2(6 + i * 12, 6)
		_top.draw_colored_polygon(_heart(at, 1.05), Color(0, 0, 0, 0.8))
		_top.draw_colored_polygon(_heart(at, 0.8), Color(0.95, 0.25, 0.3) if i < _health else Color(0.3, 0.2, 0.25))
	_top.draw_circle(Vector2(6, 21), 4.0, Color(0.6, 0.45, 0.1))
	_top.draw_circle(Vector2(6, 21), 3.0, Color(1, 0.85, 0.3))
	_text(_top, Vector2(14, 24), "x%d" % _coins, 8, Color.WHITE)


func _draw_bottom() -> void:
	for i in _weapons.size():
		var w := _weapons[i]
		var y := 10.0 * i
		var selected := i == _weapon_index
		var col := w.color if selected else Color(0.6, 0.6, 0.65)
		_text(_bottom, Vector2(0, y + 8), "%d %s" % [i + 1, w.display_name], 8, col)
		if selected:
			_bottom.draw_rect(Rect2(-4, y + 2, 2, 7), w.color)
	var x := 92.0
	var y2 := 10.0 * _weapon_index + 8.0
	if not _ammo_enabled:
		_text(_bottom, Vector2(x, y2), "munição infinita", 8, Color(0.8, 0.8, 0.8))
	elif _reload > 0.0:
		_bottom.draw_rect(Rect2(x, y2 - 6, 60, 5), Color(0, 0, 0, 0.7))
		_bottom.draw_rect(Rect2(x, y2 - 6, 60 * _reload, 5), Color(1, 0.85, 0.3))
		_text(_bottom, Vector2(x + 64, y2), "recarregando", 8, Color(1, 0.85, 0.3))
	else:
		_text(_bottom, Vector2(x, y2), "%d/%d" % [_ammo, _magazine], 8, Color(1, 0.4, 0.4) if _ammo == 0 else Color.WHITE)


func _text(ci: Control, at: Vector2, text: String, size: int, color: Color) -> void:
	var font := ThemeDB.fallback_font
	ci.draw_string_outline(font, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, 3, Color.BLACK)
	ci.draw_string(font, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, color)


func _heart(at: Vector2, s: float) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for p: Vector2 in [Vector2(0, 4.5), Vector2(-4.5, 0), Vector2(-5, -2), Vector2(-4, -4), Vector2(-2, -4.5),
			Vector2(0, -3), Vector2(2, -4.5), Vector2(4, -4), Vector2(5, -2), Vector2(4.5, 0)]:
		pts.append(at + p * s)
	return pts
