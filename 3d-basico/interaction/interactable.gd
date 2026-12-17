class_name Interactable
extends Area3D
## Área que o Interactor encontra com o raio da câmera.
## Coloque como filha de alavancas, portas, botões... e ligue o sinal.

signal interacted(by: Node)

@export var prompt := "Interagir"  ## texto mostrado na mira
@export var enabled := true


func interact(by: Node) -> void:
	if enabled:
		interacted.emit(by)
