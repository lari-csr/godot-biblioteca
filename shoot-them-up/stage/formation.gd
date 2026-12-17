class_name Formation
extends Resource
## Um grupo de inimigos iguais que entra junto, seguindo um caminho.
## O caminho é uma cena com um Path2D (em stage/paths/), desenhado a partir
## do ponto (0, 0) = onde a formação entra, no alto da tela.

@export var enemy: EnemyShipData
## Cena cujo nó raiz é um Path2D. Vazio = sem caminho (torreta presa ao chão).
@export var path: PackedScene
@export var count := 5
## Segundos entre um inimigo e o próximo (fila indiana).
@export var delay := 0.35
## Deslocamento de cada inimigo em relação ao anterior (lado a lado, em V...).
@export var offset_step := Vector2.ZERO
