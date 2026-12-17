@tool
extends AnimatableBody2D
## Plataforma que treme quando o jogador pisa, cai e reaparece depois de um tempo.
## A origem é o canto superior esquerdo.

signal fell
signal respawned

enum Phase { IDLE, SHAKING, FALLING, GONE }

@export var size := Vector2(64, 16):
	set(v):
		size = v
		_apply()
@export var shake_time := 0.45 ## Tempo tremendo antes de cair.
@export var fall_gravity := 1400.0
@export var fall_distance := 500.0 ## Some depois de cair essa distância.
@export var respawn_time := 2.0
@export var color := Color(0.8, 0.55, 0.35)

var _phase := Phase.IDLE
var _start := Vector2.ZERO
var _timer := 0.0
var _speed := 0.0
var _shake := Vector2.ZERO


func _ready() -> void:
	_apply()
	if Engine.is_editor_hint():
		return
	_start = position
	$Detector.body_entered.connect(_on_body_entered)


func _apply() -> void:
	if not is_node_ready():
		return
	var cs: CollisionShape2D = $CollisionShape2D
	(cs.shape as RectangleShape2D).size = size
	cs.position = size / 2.0
	var det: CollisionShape2D = $Detector/CollisionShape2D
	(det.shape as RectangleShape2D).size = Vector2(size.x - 4.0, 6.0)
	det.position = Vector2(size.x / 2.0, -3.0)
	queue_redraw()


func _on_body_entered(body: Node2D) -> void:
	# Só conta quem pisou por cima.
	if _phase == Phase.IDLE and body.global_position.y <= global_position.y + 4.0:
		_phase = Phase.SHAKING
		_timer = shake_time


func _physics_process(delta: float) -> void:
	if Engine.is_editor_hint():
		return
	match _phase:
		Phase.SHAKING:
			_timer -= delta
			_shake = Vector2(randf_range(-2.0, 2.0), 0.0)
			queue_redraw()
			if _timer <= 0.0:
				_phase = Phase.FALLING
				_speed = 0.0
				_shake = Vector2.ZERO
				fell.emit()
		Phase.FALLING:
			_speed += fall_gravity * delta
			position.y += _speed * delta
			if position.y - _start.y > fall_distance:
				_disappear()


func _disappear() -> void:
	_phase = Phase.GONE
	visible = false
	$CollisionShape2D.set_deferred("disabled", true)
	position = _start
	await get_tree().create_timer(respawn_time, false, true).timeout
	visible = true
	modulate.a = 0.0
	create_tween().tween_property(self, "modulate:a", 1.0, 0.3)
	$CollisionShape2D.set_deferred("disabled", false)
	queue_redraw()
	_phase = Phase.IDLE
	respawned.emit()


func _draw() -> void:
	var r := Rect2(_shake, size)
	draw_rect(r, color)
	draw_rect(Rect2(_shake, Vector2(size.x, 4)), color.lightened(0.3))
	# Rachaduras para diferenciar das outras plataformas.
	for x in range(16, int(size.x), 32):
		draw_line(_shake + Vector2(x, 4), _shake + Vector2(x + 4, size.y), color.darkened(0.4), 2.0)
