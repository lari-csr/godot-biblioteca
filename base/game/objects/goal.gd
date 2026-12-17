extends Area2D
## Porta de saída: emite "reached" quando o jogador encosta.
## A fase decide se a porta abre (ex.: precisa da chave).

signal reached(body: Node2D)

@onready var _door: ColorRect = $Door


func _ready() -> void:
	body_entered.connect(func(b: Node2D) -> void: reached.emit(b))


func open() -> void:
	_door.color = Color(0.2, 0.9, 0.5)
