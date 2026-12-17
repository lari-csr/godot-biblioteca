class_name SignPost
extends StaticBody2D
## Placa: ao interagir avisa com o texto (a fase mostra na caixa de diálogo).
## Camada 1 "mundo". Precisa de um Interactable filho.

signal read(text: String)

@export_multiline var text: String = ""


func _ready() -> void:
	$Interactable.interacted.connect(func(_by: Node2D) -> void: read.emit(text))
