@tool
class_name WalkObstacle
extends Polygon2D
## Obstáculo dentro da WalkArea (mesa, caixa). Filho da WalkArea.
## Desenhe com a ferramenta de polígono. Invisível no jogo.

## Desligado: o personagem passa por cima (ex.: um móvel que foi tirado).
@export var enabled: bool = true


func _ready() -> void:
	color = Color(1, 0.3, 0.3, 0.25) if Engine.is_editor_hint() else Color(0, 0, 0, 0)
