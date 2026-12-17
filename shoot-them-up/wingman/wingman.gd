class_name Wingman
extends Node2D
## Ajudante que acompanha a nave e atira junto.
## Fica numa posição relativa ao `leader`; no modo foco chega mais perto e na frente.
## Quem controla (a nave) liga `gun.firing` e `focused`.

@export var leader: Node2D
## Posição em relação à nave (no jogo: x = lado, y negativo = à frente).
@export var offset := Vector2(-22, 6)
@export var focus_offset := Vector2(-10, -14)
## Quanto mais alto, mais rápido alcança a posição.
@export var follow_speed := 14.0
@export var gun: ShipGun

var focused := false:
	set(v):
		focused = v
		if gun:
			gun.focused = v

var _spin := 0.0


func _ready() -> void:
	if leader:
		position = leader.position + offset


func _physics_process(delta: float) -> void:
	if leader == null:
		return
	var want := leader.position + (focus_offset if focused else offset)
	position = position.lerp(want, minf(1.0, follow_speed * delta))
	_spin += delta * 4.0
	queue_redraw()


func _draw() -> void:
	# Losango que gira, com brilho.
	var s := 5.0
	var pts := PackedVector2Array()
	for i in 4:
		pts.append(Vector2.from_angle(_spin + i * PI / 2.0) * s)
	draw_circle(Vector2.ZERO, 7.0, Color(0.4, 0.9, 1.0, 0.15))
	draw_colored_polygon(pts, Color(0.5, 0.95, 1.0))
	draw_circle(Vector2.ZERO, 2.0, Color.WHITE)
