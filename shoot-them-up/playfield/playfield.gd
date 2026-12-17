class_name Playfield
extends Node2D
## Área de jogo que rola. Tudo dentro dela é escrito como se a tela fosse
## VERTICAL: x = de um lado ao outro, y = de cima (frente) para baixo.
## Na rolagem HORIZONTAL, o nó só gira 90°: a "frente" vira a direita da tela.
## Assim o mesmo jogo, caminhos e padrões de tiro servem para as duas direções.

signal layout_changed

enum Direction { VERTICAL, HORIZONTAL }

@export var direction: Direction = Direction.VERTICAL:
	set(v):
		direction = v
		if is_inside_tree():
			apply_layout()
## Tamanho da área no modo vertical (largura, altura). Sobra espaço dos lados para o HUD.
@export var vertical_size := Vector2(288, 360)
## Tamanho no modo horizontal, já "em pé": (altura da tela, largura da tela).
@export var horizontal_size := Vector2(360, 640)
## Tamanho da tela (viewport).
@export var screen_size := Vector2(640, 360)
## Cor do fundo da área (escura e pouco saturada, para os tiros aparecerem).
@export var background := Color(0.035, 0.035, 0.09)

## Tamanho atual em coordenadas do jogo (x = lado a lado, y = da frente para trás).
var size := Vector2.ZERO


func _ready() -> void:
	apply_layout()


func apply_layout() -> void:
	if direction == Direction.VERTICAL:
		size = vertical_size
		rotation = 0.0
		position = ((screen_size - size) / 2.0).round()
	else:
		size = horizontal_size
		# Gira +90°: o "para cima" do jogo aponta para a direita da tela.
		rotation = PI / 2.0
		position = Vector2((screen_size.x + size.y) / 2.0, (screen_size.y - size.x) / 2.0).round()
	queue_redraw()
	layout_changed.emit()


func _draw() -> void:
	draw_rect(rect(), background)


## Retângulo da área em coordenadas do jogo.
func rect() -> Rect2:
	return Rect2(Vector2.ZERO, size)


## Retângulo ocupado na tela (para o HUD desenhar em volta).
func screen_rect() -> Rect2:
	var a := transform * Vector2.ZERO
	var b := transform * size
	return Rect2(a.min(b), (b - a).abs())


## Direção lida do controle (na tela) → direção no jogo.
func screen_to_field_dir(v: Vector2) -> Vector2:
	return v.rotated(-rotation)
