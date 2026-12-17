extends CanvasLayer
## Mostra os controles, o estado do personagem, a vida, a dica da mira e mensagens.

@export var player: Player3D
@export var camera_rig: CameraRig
@export var interactor: Interactor
@export var day_night: DayNight
@export var state_label: Label
@export var life_label: Label
@export var prompt_label: Label
@export var message_label: Label
@export var message_time := 2.5

var _message_tween: Tween


func _ready() -> void:
	if interactor and prompt_label:
		interactor.target_changed.connect(func(text: String) -> void: prompt_label.text = text)
		prompt_label.text = ""
	if player and player.health and life_label:
		player.health.changed.connect(func(_c: int, _m: int) -> void: _update_life())
		_update_life.call_deferred()
	if message_label:
		message_label.modulate.a = 0.0


func _process(_delta: float) -> void:
	if player == null or state_label == null:
		return
	var view := "1ª pessoa" if camera_rig and camera_rig.is_first_person() else "3ª pessoa"
	var speed := Vector2(player.velocity.x, player.velocity.z).length()
	var clock := day_night.clock_text() if day_night else "-"
	var bob := "ligado" if camera_rig and camera_rig.head_bob else "desligado"
	state_label.text = "Visão: %s\nEstado: %s\nVelocidade: %.1f m/s\nMouse: %s\nHora: %s\nBalanço: %s" % [
		view, player.state_text(), speed,
		"preso" if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED else "livre", clock, bob]


func show_message(text: String) -> void:
	if message_label == null:
		return
	message_label.text = text
	if _message_tween:
		_message_tween.kill()
	message_label.modulate.a = 1.0
	_message_tween = create_tween()
	_message_tween.tween_interval(message_time)
	_message_tween.tween_property(message_label, "modulate:a", 0.0, 0.5)


func _update_life() -> void:
	var h := player.health
	life_label.text = "Vida  " + "■".repeat(h.current) + "□".repeat(h.max_health - h.current)
