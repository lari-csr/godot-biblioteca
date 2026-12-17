@tool
class_name Door
extends StaticBody2D
## Porta que abre e fecha com set_open(). Com needs_key, abre com uma chave
## (o jogador precisa de use_key() -> bool). Camada 1 "mundo".
## O tamanho da colisão, do desenho e da sombra vem de size_tiles.

signal opened

@export var is_open: bool = false:
	set(value):
		is_open = value
		_refresh()
@export var needs_key: bool = false:
	set(value):
		needs_key = value
		queue_redraw()
@export var size_tiles: Vector2i = Vector2i(3, 1):
	set(value):
		size_tiles = value
		_refresh()
@export var tile_size: int = 16

var _message_time: float = 0.0


func _ready() -> void:
	_refresh()
	if Engine.is_editor_hint():
		return
	$Interactable.interacted.connect(_on_interacted)


## Para ligar no sinal de um botão de chão.
func set_open(value: bool) -> void:
	if value and not is_open:
		opened.emit()
	is_open = value


func _on_interacted(by: Node2D) -> void:
	if is_open:
		return
	if needs_key and by.has_method("use_key") and by.use_key():
		# Destrancada de vez: depois disso abre e fecha como porta comum.
		needs_key = false
		set_open(true)
	else:
		_message_time = 1.2
		set_process(true)
		queue_redraw()


func _process(delta: float) -> void:
	if Engine.is_editor_hint():
		return
	_message_time -= delta
	if _message_time <= 0.0:
		set_process(false)
		queue_redraw()


func _refresh() -> void:
	if not is_node_ready():
		return
	var size := Vector2(size_tiles * tile_size)
	var shape := RectangleShape2D.new()
	shape.size = size
	$Shape.shape = shape
	$Shape.set_deferred("disabled", is_open)
	var occ := OccluderPolygon2D.new()
	var h := size / 2.0
	occ.polygon = PackedVector2Array([-h, Vector2(h.x, -h.y), h, Vector2(-h.x, h.y)])
	$Occluder.occluder = occ
	$Occluder.visible = not is_open
	$Interactable.enabled = needs_key and not is_open
	var ishape := RectangleShape2D.new()
	ishape.size = size + Vector2(20, 20)
	$Interactable/Shape.shape = ishape
	queue_redraw()


func _draw() -> void:
	var size := Vector2(size_tiles * tile_size)
	var r := Rect2(-size / 2.0, size)
	if is_open:
		# Aberta: só o batente no chão.
		draw_rect(r, Color(0.2, 0.15, 0.12, 0.5))
		return
	var wood := Color(0.55, 0.36, 0.2)
	draw_rect(r, wood.darkened(0.4))
	draw_rect(r.grow(-1.0), wood)
	var vertical := size.y > size.x
	var step := float(tile_size) / 2.0
	var n := int((size.y if vertical else size.x) / step)
	for i in range(1, n):
		if vertical:
			draw_rect(Rect2(r.position.x + 1, r.position.y + i * step, size.x - 2, 1), wood.darkened(0.3))
		else:
			draw_rect(Rect2(r.position.x + i * step, r.position.y + 1, 1, size.y - 2), wood.darkened(0.3))
	if needs_key:
		draw_rect(Rect2(-4, -4, 8, 8), Color(0.95, 0.8, 0.35))
		draw_rect(Rect2(-1, -2, 2, 4), Color(0.2, 0.15, 0.1))
	if _message_time > 0.0:
		var font := ThemeDB.fallback_font
		var text := "Precisa de chave" if needs_key else "Fechada"
		var w := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 8).x
		draw_string_outline(font, Vector2(-w / 2.0, -size.y / 2.0 - 6), text, HORIZONTAL_ALIGNMENT_LEFT, -1, 8, 3, Color.BLACK)
		draw_string(font, Vector2(-w / 2.0, -size.y / 2.0 - 6), text, HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color.WHITE)
