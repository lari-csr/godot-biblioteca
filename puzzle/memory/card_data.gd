class_name CardData
extends Resource
## Uma carta da Memória: o desenho da frente (forma e cor).

@export var display_name: String = ""
@export var color: Color = Color(1, 0.4, 0.4)
## Lados do polígono (0 = círculo, 3 = triângulo...).
@export var sides: int = 0
## Desenha um furo no meio (anel).
@export var ring: bool = false
@export var rotation_degrees: float = 0.0
