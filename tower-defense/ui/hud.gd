class_name Hud
extends Control
## Barra de cima: vidas, dinheiro, onda, próxima onda e velocidade.
## Avisa os botões por sinais; quem usa atualiza com os set_*.

signal next_wave_pressed
## 0 = pausa, 1, 2, 3 = velocidade.
signal speed_pressed(speed: int)

var _lives: Label
var _money: Label
var _wave: Label
var _countdown: Label
var _next: Button
var _speed_buttons: Array[Button] = []
var _title: Label


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	offset_bottom = 56
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var bar := UiKit.panel(8)
	bar.position = Vector2(8, 6)
	bar.size = Vector2(1264, 50)
	add_child(bar)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 22)
	bar.add_child(row)
	_title = UiKit.label("", 16, UiKit.TEXT_DIM)
	row.add_child(_title)
	_lives = UiKit.label("", 20, UiKit.LIFE)
	row.add_child(_lives)
	_money = UiKit.label("", 20, UiKit.GOLD)
	row.add_child(_money)
	_wave = UiKit.label("", 18)
	row.add_child(_wave)
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(spacer)
	_countdown = UiKit.label("", 15, UiKit.TEXT_DIM)
	row.add_child(_countdown)
	_next = UiKit.button("", func() -> void: next_wave_pressed.emit(), 15)
	_next.custom_minimum_size.x = 200
	row.add_child(_next)
	var speeds := HBoxContainer.new()
	speeds.add_theme_constant_override("separation", 4)
	row.add_child(speeds)
	for s in 4:
		var b := UiKit.button("❚❚" if s == 0 else "%dx" % s, func() -> void: speed_pressed.emit(s), 15)
		b.custom_minimum_size.x = 44
		b.toggle_mode = true
		speeds.add_child(b)
		_speed_buttons.append(b)


func set_title(t: String) -> void:
	_title.text = t


func set_lives(lives: int, max_lives: int) -> void:
	_lives.text = "♥ %d/%d" % [lives, max_lives]


func set_money(m: int) -> void:
	_money.text = "$ %d" % m


func set_wave(current: int, total: int) -> void:
	_wave.text = "Onda %d/%d" % [maxi(current, 0), total]


## countdown < 0: esperando o jogador. bonus: dinheiro por chamar agora.
func set_next(can_call: bool, first: bool, countdown: float, bonus: int) -> void:
	_next.disabled = not can_call
	if first:
		_next.text = "▶ Começar (N)"
	elif can_call and bonus > 0:
		_next.text = "▶ Chamar já +$%d (N)" % bonus
	else:
		_next.text = "▶ Próxima onda (N)"
	_countdown.text = "Próxima em %ds" % ceili(countdown) if countdown > 0.0 else ""


func set_speed(s: int) -> void:
	for i in _speed_buttons.size():
		_speed_buttons[i].set_pressed_no_signal(i == s)
