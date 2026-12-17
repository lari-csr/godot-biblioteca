class_name Builder
extends Node2D
## Construir, selecionar, melhorar e vender torres.
## Prévia na grade: verde se pode, vermelho se não pode, com o alcance.
## No labirinto, mostra a rota dos inimigos e como ela ficaria.

signal placed(tower: Tower)
signal upgraded(tower: Tower)
signal sold(tower: Tower, refund: int)
signal selection_changed(tower: Tower)
signal placing_changed(data: TowerData)
signal failed(reason: String)

@export var grid: BuildGrid
@export var wallet: Wallet
@export var towers_parent: Node2D
@export var projectile_parent: Node2D
## Só no modo labirinto.
@export var router: MazeRouter
## Entradas e destino das rotas (células), para o labirinto.
@export var route_starts: Array[Vector2i] = []
@export var route_goal: Vector2i
@export var enemy_group: StringName = &"enemies"
@export var tower_group: StringName = &"towers"
## Parte do valor gasto que volta ao vender.
@export_range(0.0, 1.0) var sell_ratio: float = 0.7
@export var ok_color: Color = Color(0.3, 1.0, 0.4)
@export var bad_color: Color = Color(1.0, 0.3, 0.3)

var placing: TowerData
var selected: Tower
var hover := Vector2i(-999, -999)
var _routes: Array[PackedVector2Array] = []
var _preview_routes: Array[PackedVector2Array] = []
var _reason := ""
var _recheck := 0.0


func _ready() -> void:
	z_index = 20
	if router:
		router.routes_changed.connect(_refresh_routes)
		_refresh_routes.call_deferred()


## Revê a prévia de vez em quando (inimigos andam, dinheiro muda).
## Usa o relógio real: funciona com o jogo pausado.
func _process(_delta: float) -> void:
	var now := Time.get_ticks_msec() / 1000.0
	if placing and now >= _recheck:
		_recheck = now + 0.15
		_update_hover(true)


# --- ações (chamadas pela interface e pelas teclas) ---

func start_placing(d: TowerData) -> void:
	select(null)
	placing = d
	_update_hover(true)
	placing_changed.emit(d)


func cancel() -> void:
	if placing:
		placing = null
		_preview_routes.clear()
		placing_changed.emit(null)
		queue_redraw()
	else:
		select(null)


func select(t: Tower) -> void:
	if selected and is_instance_valid(selected):
		selected.show_range = false
		selected.queue_redraw()
	selected = t
	if t:
		t.show_range = true
		t.queue_redraw()
	selection_changed.emit(t)


func upgrade_selected() -> bool:
	if not selected:
		return false
	if not selected.can_upgrade():
		failed.emit("Nível máximo")
		return false
	if not wallet.pay(selected.data.upgrade_cost(selected.level)):
		failed.emit("Dinheiro insuficiente")
		return false
	selected.upgrade()
	_refresh_support()
	upgraded.emit(selected)
	selection_changed.emit(selected)
	return true


func sell_selected() -> int:
	if not selected:
		return 0
	var t := selected
	var refund := t.sell_value(sell_ratio)
	select(null)
	wallet.add(refund)
	t.remove_from_group(tower_group)
	t.queue_free()
	grid.release(t.cell)
	_refresh_support()
	sold.emit(t, refund)
	return refund


func cycle_target_selected() -> void:
	if selected and not selected.is_support():
		selected.cycle_targeting()
		selection_changed.emit(selected)


## Motivo para não construir ("" = pode).
func reason(cell: Vector2i, d: TowerData) -> String:
	if not grid.in_bounds(cell):
		return "Fora do mapa"
	if not grid.is_free(cell):
		return "Já tem uma torre"
	if not grid.tile_buildable(cell):
		return "Não dá para construir aqui"
	if router:
		if _enemy_on(cell):
			return "Tem inimigo aqui"
		if router.would_block(cell, route_starts, route_goal) or _would_trap_enemy(cell):
			return "Fecharia a passagem"
	if d and not wallet.can_pay(d.cost):
		return "Dinheiro insuficiente"
	return ""


func try_place(cell: Vector2i) -> Tower:
	var r := reason(cell, placing)
	if r != "":
		failed.emit(r)
		return null
	wallet.pay(placing.cost)
	var t := Tower.new()
	t.data = placing
	t.cell = cell
	t.projectile_parent = projectile_parent
	t.enemy_group = enemy_group
	t.tower_group = tower_group
	t.position = grid.center(cell)
	towers_parent.add_child(t)
	grid.occupy(cell, t)
	_refresh_support()
	placed.emit(t)
	return t


# --- entrada do mouse ---

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		_update_hover()
	elif event is InputEventMouseButton and event.pressed:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT:
			_click(grid.cell_at(get_local_mouse_position()), mb.shift_pressed)
			get_viewport().set_input_as_handled()
		elif mb.button_index == MOUSE_BUTTON_RIGHT:
			cancel()
			get_viewport().set_input_as_handled()


func _click(cell: Vector2i, keep: bool) -> void:
	if placing:
		var t := try_place(cell)
		if t and not (keep and wallet.can_pay(placing.cost)):
			cancel()
		_update_hover(true)
	else:
		var o := grid.occupant(cell)
		select(o as Tower if o is Tower and o != selected else null)


func _update_hover(force: bool = false) -> void:
	var c := grid.cell_at(get_local_mouse_position())
	if c == hover and not force:
		return
	hover = c
	_reason = reason(c, placing) if placing else ""
	_preview_routes.clear()
	if placing and router and _reason == "":
		for s in route_starts:
			_preview_routes.append(router.route_if_blocked(c, s, route_goal))
	queue_redraw()


func _enemy_on(cell: Vector2i) -> bool:
	for n in get_tree().get_nodes_in_group(enemy_group):
		var e := n as Enemy
		if e and e.is_alive() and not e.data.flying:
			if grid.cell_at(e.position) == cell or grid.cell_at(e.next_point()) == cell:
				return true
	return false


## Um inimigo no meio do labirinto ficaria preso?
func _would_trap_enemy(cell: Vector2i) -> bool:
	var starts: Array[Vector2i] = []
	for n in get_tree().get_nodes_in_group(enemy_group):
		var e := n as Enemy
		if e and e.is_targetable() and not e.data.flying:
			var c := grid.cell_at(e.next_point())
			if not starts.has(c):
				starts.append(c)
	return not starts.is_empty() and router.would_block(cell, starts, route_goal)


func _refresh_support() -> void:
	Tower.refresh_support(get_tree().get_nodes_in_group(tower_group))


func _refresh_routes() -> void:
	_routes.clear()
	for s in route_starts:
		_routes.append(router.route(s, route_goal))
	_update_hover(true)


func _draw() -> void:
	var cs := grid.cell_size()
	# rotas atuais (labirinto)
	var shown := _preview_routes if not _preview_routes.is_empty() else _routes
	var faint := 0.55 if not _preview_routes.is_empty() else 0.3
	for r in shown:
		_draw_route(r, Color(1, 0.95, 0.6, faint))
	if not placing or not grid.in_bounds(hover):
		return
	var center := grid.center(hover)
	var ok := _reason == ""
	var col := ok_color if ok else bad_color
	var rect := Rect2(center - cs / 2.0, cs)
	draw_rect(rect, Color(col.r, col.g, col.b, 0.25))
	draw_rect(rect, col, false, 2.0)
	var rng := placing.range_at(1)
	draw_circle(center, rng, Color(col.r, col.g, col.b, 0.08))
	draw_arc(center, rng, 0, TAU, 64, Color(col.r, col.g, col.b, 0.6), 2.0)
	TowerData.draw_icon(self, placing, center, 20.0, 0.75)
	if not ok:
		var font := ThemeDB.fallback_font
		var w := font.get_string_size(_reason, HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x
		var at := center + Vector2(-w / 2.0, cs.y * 0.5 + 18)
		draw_rect(Rect2(at + Vector2(-6, -15), Vector2(w + 12, 21)), Color(0, 0, 0, 0.7))
		draw_string(font, at, _reason, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, bad_color)


## Linha tracejada com setinhas.
func _draw_route(r: PackedVector2Array, c: Color) -> void:
	for i in r.size() - 1:
		var a := r[i]
		var b := r[i + 1]
		var mid := a.lerp(b, 0.5)
		draw_line(a.lerp(b, 0.2), a.lerp(b, 0.8), c, 3.0)
		if i % 2 == 0:
			var dir := (b - a).normalized()
			draw_colored_polygon(PackedVector2Array([mid + dir * 6, mid - dir * 4 + dir.orthogonal() * 5,
				mid - dir * 4 - dir.orthogonal() * 5]), c)
