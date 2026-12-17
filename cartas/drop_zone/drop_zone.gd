class_name DropZone
extends Node2D
## Área onde dá para soltar carta. Destaca quando aceita a carta segurada.
## AREA: cartas sem alvo (soltas na mesa). TARGET: alvo da seta (um inimigo).

signal card_dropped(card: CardView)

enum Kind { AREA, TARGET }

@export var kind: Kind = Kind.AREA
## Tamanho, centrado na posição.
@export var size: Vector2 = Vector2(400, 200)
## Mostra o retângulo mesmo sem carta (útil para ver onde fica).
@export var always_visible: bool = false
@export var color: Color = Color(1, 0.85, 0.3)
@export var label: String = ""
## Opcional: filtro extra (recebe CardData, devolve bool).
var filter: Callable = Callable()

## A carta segurada pode vir aqui (a área aparece fraca).
var active: bool = false:
	set(v):
		if active != v:
			active = v
			queue_redraw()
## A carta está em cima e seria aceita (a área brilha).
var highlighted: bool = false:
	set(v):
		if highlighted != v:
			highlighted = v
			queue_redraw()


func accepts(card: CardData) -> bool:
	if not card or not is_visible_in_tree():
		return false
	if card.needs_target() != (kind == Kind.TARGET):
		return false
	return not filter.is_valid() or filter.call(card)


func contains(global_point: Vector2) -> bool:
	return Rect2(-size / 2.0, size).has_point(to_local(global_point))


func _draw() -> void:
	if not (active or highlighted or always_visible):
		return
	var r := Rect2(-size / 2.0, size)
	var a := 0.9 if highlighted else 0.35
	draw_rect(r, Color(color, 0.18 if highlighted else 0.06))
	# Borda tracejada.
	var dash := 12.0
	for side in 4:
		var p0: Vector2 = [r.position, r.position + Vector2(r.size.x, 0), r.end, r.position + Vector2(0, r.size.y)][side]
		var p1: Vector2 = [r.position + Vector2(r.size.x, 0), r.end, r.position + Vector2(0, r.size.y), r.position][side]
		var n := int(p0.distance_to(p1) / dash)
		for i in range(0, n, 2):
			draw_line(p0.lerp(p1, float(i) / n), p0.lerp(p1, float(i + 1) / n), Color(color, a), 3.0 if highlighted else 2.0)
	if label != "":
		var font := ThemeDB.fallback_font
		draw_string(font, Vector2(r.position.x, r.position.y + r.size.y / 2.0 + 6), label, HORIZONTAL_ALIGNMENT_CENTER, r.size.x, 18, Color(color, a))
