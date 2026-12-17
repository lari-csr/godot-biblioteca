class_name HidingSpot
extends Node2D
## Esconderijo onde o inimigo não vê o jogador.
## - Moita (BUSH): entre andando. Escondido se não estiver correndo nem atacando.
##   Precisa de um Area2D filho "Cover" (máscara 2 "jogador").
## - Armário (CLOSET): interaja para entrar e para sair.
##   Precisa de um Interactable filho. O jogador precisa de toggle_hide(spot).
## O jogador chama set_cover(spot, dentro) e lê exit_point().

enum Kind { BUSH, CLOSET }

@export var kind: Kind = Kind.BUSH
@export var color: Color = Color(0.25, 0.55, 0.3)

var occupied: bool = false
var _player_inside: bool = false


func _ready() -> void:
	if kind == Kind.BUSH:
		# Fica na frente de quem passa dentro.
		z_index = 1
		var cover := $Cover as Area2D
		cover.body_entered.connect(_on_cover.bind(true))
		cover.body_exited.connect(_on_cover.bind(false))
	else:
		$Interactable.interacted.connect(func(by: Node2D) -> void:
			if by.has_method("toggle_hide"):
				by.toggle_hide(self))


func _on_cover(body: Node2D, inside: bool) -> void:
	if body.has_method("set_cover"):
		body.set_cover(self, inside)
		_player_inside = inside
		queue_redraw()


## Onde o jogador aparece ao sair do armário.
func exit_point() -> Vector2:
	return global_position + Vector2(0, 14)


func set_occupied(value: bool) -> void:
	occupied = value
	queue_redraw()


func _draw() -> void:
	if kind == Kind.BUSH:
		var a := 0.6 if _player_inside else 1.0
		var g := color
		for p: Vector3 in [Vector3(-8, -6, 8), Vector3(8, -6, 8), Vector3(0, -10, 9), Vector3(-4, -2, 7), Vector3(5, -1, 7)]:
			draw_circle(Vector2(p.x, p.y), p.z, Color(g.darkened(0.25), a))
		for p: Vector3 in [Vector3(-6, -9, 5), Vector3(6, -9, 5), Vector3(0, -13, 5), Vector3(-1, -5, 5)]:
			draw_circle(Vector2(p.x, p.y), p.z, Color(g, a))
		for p: Vector2 in [Vector2(-7, -11), Vector2(3, -14), Vector2(7, -7)]:
			draw_rect(Rect2(p, Vector2(1, 1)), Color(g.lightened(0.4), a))
	else:
		var wood := color
		draw_rect(Rect2(-9, -30, 18, 30), wood.darkened(0.4))
		draw_rect(Rect2(-8, -29, 16, 28), wood)
		draw_rect(Rect2(-0.5, -29, 1, 28), wood.darkened(0.45))
		draw_rect(Rect2(-3, -16, 1, 3), Color(0.9, 0.8, 0.4))
		draw_rect(Rect2(2, -16, 1, 3), Color(0.9, 0.8, 0.4))
		if occupied:
			# frestinha com olhos
			draw_rect(Rect2(-1.5, -22, 3, 6), Color(0.05, 0.05, 0.08))
			draw_rect(Rect2(-1, -20, 1, 1), Color.WHITE)
			draw_rect(Rect2(0.5, -20, 1, 1), Color.WHITE)
