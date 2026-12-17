extends CanvasLayer
## HUD da fase de teste: contador de moedas, lista de habilidades ligadas,
## barra do chefe e mensagens (estes dois são criados por código).

@onready var _coins: Label = %Coins
@onready var _abilities: Label = %Abilities

var _boss_box: VBoxContainer
var _boss_bar: ProgressBar
var _boss_name: Label
var _message: Label
var _message_tween: Tween


func _ready() -> void:
	_boss_box = VBoxContainer.new()
	_boss_box.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_boss_box.position = Vector2(-200, 16)
	_boss_box.custom_minimum_size = Vector2(400, 0)
	_boss_box.visible = false
	add_child(_boss_box)
	_boss_name = Label.new()
	_boss_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_boss_name.add_theme_constant_override("outline_size", 6)
	_boss_name.add_theme_color_override("font_outline_color", Color.BLACK)
	_boss_box.add_child(_boss_name)
	_boss_bar = ProgressBar.new()
	_boss_bar.show_percentage = false
	_boss_bar.custom_minimum_size = Vector2(400, 14)
	var fill := StyleBoxFlat.new()
	fill.bg_color = Color(0.9, 0.25, 0.3)
	_boss_bar.add_theme_stylebox_override("fill", fill)
	_boss_box.add_child(_boss_bar)
	_message = Label.new()
	_message.set_anchors_preset(Control.PRESET_CENTER)
	_message.position = Vector2(-300, -120)
	_message.custom_minimum_size = Vector2(600, 0)
	_message.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_message.add_theme_font_size_override("font_size", 32)
	_message.add_theme_constant_override("outline_size", 8)
	_message.add_theme_color_override("font_outline_color", Color.BLACK)
	_message.modulate.a = 0.0
	add_child(_message)


func show_boss(title: String, current: int, maximum: int) -> void:
	_boss_box.visible = true
	_boss_name.text = title
	set_boss_health(current, maximum)


func set_boss_health(current: int, maximum: int) -> void:
	_boss_bar.max_value = maximum
	_boss_bar.value = current


func hide_boss() -> void:
	_boss_box.visible = false


func show_message(text: String) -> void:
	_message.text = text
	if _message_tween:
		_message_tween.kill()
	_message.modulate.a = 1.0
	_message_tween = create_tween()
	_message_tween.tween_interval(2.0)
	_message_tween.tween_property(_message, "modulate:a", 0.0, 0.5)


func set_coins(count: int, total: int) -> void:
	_coins.text = "Moedas: %d / %d" % [count, total]
	_coins.pivot_offset = _coins.size / 2.0
	_coins.scale = Vector2(1.25, 1.25)
	create_tween().tween_property(_coins, "scale", Vector2.ONE, 0.2)


func set_abilities(text: String) -> void:
	_abilities.text = text
