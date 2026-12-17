class_name ScrollLayer
extends Node2D
## Uma camada do fundo que rola para baixo (no jogo) sem parar.
## Várias camadas com velocidades diferentes = paralaxe.
## O desenho é gerado com formas simples a partir de uma semente (sem imagens).

enum Kind { STARS, NEBULA, HULL, STREAKS }

@export var kind: Kind = Kind.STARS
## Pixels por segundo. Camadas mais "perto" andam mais rápido.
@export var speed := 30.0
@export var color := Color(0.6, 0.7, 0.9)
## Quantidade de peças por tela.
@export var density := 40
@export var seed_value := 1
## Tamanho da área (o Playfield passa no setup).
@export var size := Vector2(288, 360)

var offset := 0.0
var _tile := 400.0
var _items: Array = []  # [posição, tamanho, variação]


func _ready() -> void:
	setup(size)


## Gera as peças para o tamanho dado (chame de novo se a área mudar).
func setup(new_size: Vector2) -> void:
	size = new_size
	_tile = size.y + 80.0
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	_items.clear()
	var n := int(density * _tile / 360.0)
	for i in n:
		var p := Vector2(rng.randf() * size.x, rng.randf() * _tile)
		var s: Vector2
		match kind:
			Kind.STARS: s = Vector2.ONE * rng.randf_range(0.5, 1.6)
			Kind.NEBULA: s = Vector2.ONE * rng.randf_range(30, 90)
			Kind.HULL: s = Vector2(rng.randf_range(40, 120), rng.randf_range(30, 110))
			Kind.STREAKS: s = Vector2(1, rng.randf_range(8, 22))
		_items.append([p, s, rng.randf()])
	queue_redraw()


func _process(delta: float) -> void:
	offset = fmod(offset + speed * delta, _tile)
	queue_redraw()


func _draw() -> void:
	for k in 2:
		var dy := offset - _tile * k
		for it: Array in _items:
			var p: Vector2 = it[0] + Vector2(0, dy)
			var s: Vector2 = it[1]
			if p.y - s.y > size.y or p.y + s.y < -s.y * 2.0:
				continue
			_draw_item(p, s, it[2])


func _draw_item(p: Vector2, s: Vector2, v: float) -> void:
	match kind:
		Kind.STARS:
			draw_rect(Rect2(p, s), Color(color, 0.4 + v * 0.6))
		Kind.NEBULA:
			draw_circle(p, s.x, Color(color, 0.05 + v * 0.05))
			draw_circle(p + Vector2(s.x * 0.4, s.x * 0.2), s.x * 0.6, Color(color, 0.06))
		Kind.HULL:
			# Placa de metal: fundo, borda e luzinhas.
			var r := Rect2(p - s / 2.0, s)
			draw_rect(r, color)
			draw_rect(r, color.lightened(0.15), false, 1.0)
			draw_rect(r.grow(-6), color.darkened(0.15), false, 1.0)
			if v > 0.4:
				draw_rect(Rect2(r.position + Vector2(4, 4), Vector2(3, 3)), Color(0.9, 0.6, 0.2, 0.5))
		Kind.STREAKS:
			draw_line(p, p + Vector2(0, s.y), Color(color, 0.25 + v * 0.3), 1.0)
