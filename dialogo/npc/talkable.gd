class_name Talkable
extends Area2D
## Área de conversa de um NPC. Quando o jogador entra, mostra "[E] Conversar"
## e emite talk_requested ao apertar interact. Quem ouve começa o diálogo.

signal talk_requested(talkable: Talkable)
signal player_near_changed(near: bool)

## Qual nó do JSON começa a conversa (ex.: "zilda").
@export var start_node: String = ""
## Grupo do corpo do jogador.
@export var player_group: StringName = &"player"
@export var radius: float = 70.0:
	set(v):
		radius = v
		_update_shape()
## Altura do aviso acima do NPC.
@export var prompt_offset: float = 70.0
@export var prompt_text: String = "NPC_TALK"

var near: bool = false
var enabled: bool = true
var _shape: CollisionShape2D


func _ready() -> void:
	collision_layer = 0
	collision_mask = 1 << 1  # camada 2: jogador
	monitoring = true
	_shape = CollisionShape2D.new()
	add_child(_shape)
	_update_shape()
	body_entered.connect(_on_body.bind(true))
	body_exited.connect(_on_body.bind(false))


func _update_shape() -> void:
	if _shape:
		var c := CircleShape2D.new()
		c.radius = radius
		_shape.shape = c


func _on_body(body: Node2D, entered: bool) -> void:
	if body.is_in_group(player_group):
		near = entered
		player_near_changed.emit(near)
		queue_redraw()


func _unhandled_input(event: InputEvent) -> void:
	if near and enabled and event.is_action_pressed("interact"):
		get_viewport().set_input_as_handled()
		talk_requested.emit(self)


func _draw() -> void:
	if not near or not enabled:
		return
	var font := ThemeDB.fallback_font
	var t := tr(prompt_text)
	var w := font.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x + 16
	var r := Rect2(Vector2(-w / 2.0, -prompt_offset - 26), Vector2(w, 24))
	draw_rect(r, Color(0, 0, 0, 0.7))
	draw_string(font, r.position + Vector2(8, 18), t, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color(1, 0.95, 0.7))
