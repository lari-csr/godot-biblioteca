@tool
class_name WalkArea
extends Polygon2D
## Chão onde o personagem pode andar. Desenhe o contorno com a ferramenta de
## polígono do editor. Obstáculos (mesa, caixa) são filhos WalkObstacle.
## find_path() acha o caminho mais curto desviando deles.

## Distância mínima das bordas e dos obstáculos.
@export var margin: float = 4.0
## Cor no modo debug (F1).
@export var debug_color: Color = Color(0.3, 1, 0.4, 0.25)

var show_debug: bool = false:
	set(v):
		show_debug = v
		queue_redraw()

# Polígonos já com a margem aplicada (o de fora encolhido, os obstáculos inchados).
var _outer: PackedVector2Array
var _holes: Array[PackedVector2Array] = []
# Pontos onde o caminho pode virar (cantos).
var _nodes: PackedVector2Array


func _ready() -> void:
	# O chão é invisível no jogo; só aparece no editor e no debug.
	color = Color(0.3, 1, 0.4, 0.15) if Engine.is_editor_hint() else Color(0, 0, 0, 0)
	rebuild()


## Recalcula as margens. Chame se mudar o polígono ou os obstáculos durante o jogo.
func rebuild() -> void:
	_outer = _to_parent_space(polygon)
	var shrunk := Geometry2D.offset_polygon(_outer, -margin)
	if not shrunk.is_empty():
		_outer = shrunk[0]
	_holes.clear()
	for child in get_children():
		var ob := child as WalkObstacle
		if ob and ob.enabled and ob.polygon.size() >= 3:
			var poly := PackedVector2Array()
			for p in ob.polygon:
				poly.append(ob.position + p)
			var grown := Geometry2D.offset_polygon(_to_parent_space(poly), margin)
			_holes.append(grown[0] if not grown.is_empty() else _to_parent_space(poly))
	_nodes = PackedVector2Array()
	for p in _outer:
		_nodes.append(p)
	for h in _holes:
		for p in h:
			# Só cantos dentro do chão servem de passagem.
			if is_walkable(p, 0.5):
				_nodes.append(p)


func _to_parent_space(poly: PackedVector2Array) -> PackedVector2Array:
	var out := PackedVector2Array()
	for p in poly:
		out.append(position + p)
	return out


## O ponto (em coordenadas do pai) está no chão e fora dos obstáculos?
func is_walkable(p: Vector2, tolerance: float = 0.0) -> bool:
	if not Geometry2D.is_point_in_polygon(p, _outer) and _distance_to_poly(p, _outer) > tolerance:
		return false
	for h in _holes:
		if Geometry2D.is_point_in_polygon(p, h) and _distance_to_poly(p, h) > tolerance:
			return false
	return true


## Ponto andável mais perto de p.
func closest_point(p: Vector2) -> Vector2:
	if _outer.is_empty():
		rebuild()
	if is_walkable(p):
		return p
	var best := p
	var best_d := INF
	for poly: PackedVector2Array in [_outer] + _holes:
		for i in poly.size():
			var q := Geometry2D.get_closest_point_to_segment(p, poly[i], poly[(i + 1) % poly.size()])
			var d := p.distance_to(q)
			if d < best_d and is_walkable(q, 0.6):
				best_d = d
				best = q
	return best


## Caminho de from até to (a lista começa depois de from). Vazio se não tiver caminho.
func find_path(from: Vector2, to: Vector2) -> PackedVector2Array:
	if _outer.is_empty():
		rebuild()
	from = closest_point(from)
	to = closest_point(to)
	if _visible(from, to):
		return PackedVector2Array([to])
	# Busca A* no grafo de cantos (from e to entram como pontos extras).
	var pts := PackedVector2Array([from, to])
	pts.append_array(_nodes)
	var n := pts.size()
	var g := PackedFloat32Array()
	g.resize(n)
	g.fill(INF)
	var came := PackedInt32Array()
	came.resize(n)
	came.fill(-1)
	var closed := PackedByteArray()
	closed.resize(n)
	g[0] = 0.0
	var open: Array[int] = [0]
	while not open.is_empty():
		var best_i := 0
		for k in open.size():
			if g[open[k]] + pts[open[k]].distance_to(to) < g[open[best_i]] + pts[open[best_i]].distance_to(to):
				best_i = k
		var cur: int = open[best_i]
		open.remove_at(best_i)
		if cur == 1:
			break
		closed[cur] = 1
		for nxt in n:
			if closed[nxt] == 1 or nxt == cur:
				continue
			var cost := g[cur] + pts[cur].distance_to(pts[nxt])
			if cost < g[nxt] and _visible(pts[cur], pts[nxt]):
				g[nxt] = cost
				came[nxt] = cur
				if not nxt in open:
					open.append(nxt)
	if came[1] < 0:
		return PackedVector2Array()
	var path := PackedVector2Array()
	var c := 1
	while c != 0:
		path.insert(0, pts[c])
		c = came[c]
	return path


## Dá para andar em linha reta de a até b?
func _visible(a: Vector2, b: Vector2) -> bool:
	if a.distance_to(b) < 0.5:
		return true
	if not is_walkable((a + b) / 2.0, 0.5):
		return false
	for poly: PackedVector2Array in [_outer] + _holes:
		for i in poly.size():
			var p1 := poly[i]
			var p2 := poly[(i + 1) % poly.size()]
			var hit: Variant = Geometry2D.segment_intersects_segment(a, b, p1, p2)
			if hit == null:
				continue
			# Encostar num canto (começo ou fim do trecho) não conta como atravessar.
			var h: Vector2 = hit
			if h.distance_to(a) > 0.5 and h.distance_to(b) > 0.5:
				return false
	# Confere alguns pontos no meio (cantos côncavos).
	for t: float in [0.25, 0.75]:
		if not is_walkable(a.lerp(b, t), 0.5):
			return false
	return true


func _distance_to_poly(p: Vector2, poly: PackedVector2Array) -> float:
	var best := INF
	for i in poly.size():
		best = minf(best, p.distance_to(Geometry2D.get_closest_point_to_segment(p, poly[i], poly[(i + 1) % poly.size()])))
	return best


func _draw() -> void:
	if not show_debug or Engine.is_editor_hint():
		return
	# _outer está no espaço do pai: desconta a posição.
	var outer := PackedVector2Array()
	for p in _outer:
		outer.append(p - position)
	if outer.size() >= 3:
		draw_colored_polygon(outer, debug_color)
		draw_polyline(outer + PackedVector2Array([outer[0]]), Color(0.3, 1, 0.4), 1.0)
	for h in _holes:
		var hole := PackedVector2Array()
		for p in h:
			hole.append(p - position)
		draw_colored_polygon(hole, Color(1, 0.3, 0.3, 0.3))
		draw_polyline(hole + PackedVector2Array([hole[0]]), Color(1, 0.4, 0.4), 1.0)
