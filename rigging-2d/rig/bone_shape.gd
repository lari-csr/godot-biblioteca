@tool
class_name BoneShape
extends Polygon2D
## Visual de uma parte do corpo: gera o polígono a partir de medidas simples.
## Fica como filho do Bone2D e gira junto com ele (associação rígida ao osso).
## O desenho vai ao longo do +x local, do início (0) até `length`.

enum Kind {
	CAPSULE,  ## membro: largura do início ao fim, pontas arredondadas
	ELLIPSE,  ## cabeça, mão
	BOX,  ## tronco: retângulo com cantos arredondados
	FOOT,  ## pé: calcanhar atrás do tornozelo, ponta à frente, sola embaixo
}

@export var kind: Kind = Kind.CAPSULE:
	set(v):
		kind = v
		rebuild()
@export var length := 40.0:
	set(v):
		length = v
		rebuild()
@export var width_start := 14.0:
	set(v):
		width_start = v
		rebuild()
@export var width_end := 10.0:
	set(v):
		width_end = v
		rebuild()
## Pontos por arco (mais = mais redondo).
@export_range(3, 24) var segments := 8:
	set(v):
		segments = v
		rebuild()


func _ready() -> void:
	rebuild()


## Refaz o polígono com as medidas atuais.
func rebuild() -> void:
	match kind:
		Kind.CAPSULE:
			polygon = _capsule()
		Kind.ELLIPSE:
			polygon = _ellipse(Vector2(length / 2.0, 0), length / 2.0, width_start / 2.0)
		Kind.BOX:
			polygon = _box()
		Kind.FOOT:
			polygon = _foot()


func _arc(c: Vector2, r: float, from: float, to: float) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in segments + 1:
		pts.append(c + Vector2.from_angle(lerpf(from, to, float(i) / segments)) * r)
	return pts


func _capsule() -> PackedVector2Array:
	var r0 := width_start / 2.0
	var r1 := width_end / 2.0
	var pts := _arc(Vector2.ZERO, r0, PI / 2.0, PI * 1.5)
	pts.append_array(_arc(Vector2(length, 0), r1, -PI / 2.0, PI / 2.0))
	return pts


func _ellipse(c: Vector2, rx: float, ry: float) -> PackedVector2Array:
	var pts := PackedVector2Array()
	var n := segments * 4
	for i in n:
		var a := TAU * i / n
		pts.append(c + Vector2(cos(a) * rx, sin(a) * ry))
	return pts


func _box() -> PackedVector2Array:
	# Largura no início e no fim (tronco mais largo no peito), cantos de raio 4.
	var r := 4.0
	var h0 := width_start / 2.0
	var h1 := width_end / 2.0
	var pts := PackedVector2Array()
	pts.append_array(_arc(Vector2(r, -h0 + r), r, PI, PI * 1.5))
	pts.append_array(_arc(Vector2(length - r, -h1 + r), r, -PI / 2.0, 0.0))
	pts.append_array(_arc(Vector2(length - r, h1 - r), r, 0.0, PI / 2.0))
	pts.append_array(_arc(Vector2(r, h0 - r), r, PI / 2.0, PI))
	return pts


func _foot() -> PackedVector2Array:
	# +x = para a frente; +y = para baixo (sola). width_start = altura do pé.
	var h := width_start
	return PackedVector2Array([Vector2(-7, -3), Vector2(4, -4), Vector2(length - 2, h * 0.35),
		Vector2(length, h - 2), Vector2(length - 2, h), Vector2(-7, h), Vector2(-9, h * 0.5)])
