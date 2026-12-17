extends CanvasLayer
## HUD: placar, cronômetro, vidas, inventário, mensagens e dica de controles.

@onready var _score: Label = %ScoreLabel
@onready var _time: Label = %TimeLabel
@onready var _hearts: Hearts = %Hearts
@onready var _message: Label = %Message
@onready var inventory_bar: InventoryBar = %InventoryBar

var _msg_tween: Tween


func set_score(v: int) -> void:
	_score.text = "Pontos: %d" % v


func set_time(t: float) -> void:
	_time.text = Stopwatch.format_time(t)


func set_max_lives(v: int) -> void:
	_hearts.max_value = v


func set_lives(v: int) -> void:
	_hearts.value = v


func show_message(text: String, duration := 1.5) -> void:
	_message.text = text
	_message.modulate.a = 1.0
	if _msg_tween:
		_msg_tween.kill()
	_msg_tween = create_tween()
	_msg_tween.tween_interval(duration)
	_msg_tween.tween_property(_message, "modulate:a", 0.0, 0.4)
