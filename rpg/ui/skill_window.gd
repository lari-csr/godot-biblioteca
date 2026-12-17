class_name SkillWindow
extends GameWindow
## Árvore de habilidades: clique para liberar; arraste uma ativa para a barra (1 a 4).

signal message(text: String, good: bool)

const CELL := Vector2(190, 110)

var tree: SkillTree
var bar: SkillBar
var stats: CharacterStats
var _points: Label
var _canvas: Control
var _nodes: Array[SkillNode] = []


func _init() -> void:
	super("Habilidades", Vector2(640, 540))


func setup(p_tree: SkillTree, p_bar: SkillBar, p_stats: CharacterStats) -> void:
	tree = p_tree
	bar = p_bar
	stats = p_stats
	_points = UiKit.label("", 17, UiKit.GOOD)
	body.add_child(_points)
	var cols := HBoxContainer.new()
	for t in ["Guerreiro", "Defesa", "Magia"]:
		var l := UiKit.label(t, 14, UiKit.TEXT_DIM)
		l.custom_minimum_size.x = CELL.x
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		cols.add_child(l)
	body.add_child(cols)
	_canvas = Control.new()
	_canvas.custom_minimum_size = Vector2(CELL.x * 3, CELL.y * 3)
	_canvas.draw.connect(_draw_lines)
	body.add_child(_canvas)
	for s in tree.skills:
		var n := SkillNode.new()
		n.skill = s
		n.window = self
		n.position = Vector2(s.tree_pos.x * CELL.x + CELL.x / 2.0 - 32, s.tree_pos.y * CELL.y + 8)
		_canvas.add_child(n)
		_nodes.append(n)
	body.add_child(UiKit.label("Barra de atalhos (arraste habilidades ativas aqui · clique direito limpa)", 12, UiKit.TEXT_DIM))
	var row := HBoxContainer.new()
	body.add_child(row)
	for i in bar.size:
		var v := SkillSlotView.new()
		v.bar = bar
		v.index = i
		v.stats = stats
		row.add_child(v)
	tree.changed.connect(func() -> void: if visible: refresh())


func refresh() -> void:
	_points.text = "Pontos de habilidade: %d  (ganha 1 por nível)" % tree.points
	for n in _nodes:
		n.queue_redraw()
	_canvas.queue_redraw()


func try_learn(s: SkillData) -> void:
	var why := tree.can_learn(s)
	if why == "":
		tree.learn(s)
		message.emit("Liberou %s" % s.display_name, true)
	else:
		message.emit(why, false)
	refresh()


func _center_of(s: SkillData) -> Vector2:
	return Vector2(s.tree_pos.x * CELL.x + CELL.x / 2.0, s.tree_pos.y * CELL.y + 40)


func _draw_lines() -> void:
	for s in tree.skills:
		for r in s.requires:
			var col := UiKit.GOOD if tree.is_learned(r) else Color(0.35, 0.37, 0.45)
			_canvas.draw_line(_center_of(r) + Vector2(0, 32), _center_of(s) - Vector2(0, 32), col, 3.0)


## Um nó da árvore.
class SkillNode:
	extends Control
	var skill: SkillData
	var window: SkillWindow

	func _ready() -> void:
		custom_minimum_size = Vector2(64, 64)
		size = custom_minimum_size
		mouse_filter = Control.MOUSE_FILTER_STOP

	func _get_tooltip(_p: Vector2) -> String:
		var why := window.tree.can_learn(skill)
		var state := "Liberada" if why == "Já liberada" else ("Clique para liberar (%d ponto)" % skill.cost if why == "" else why)
		var drag := "\nArraste para a barra de atalhos" if skill.is_active() and window.tree.is_learned(skill) else ""
		return "%s\n%s\n%s\n%s%s" % [skill.display_name, skill.description, skill.summary(), state, drag]

	func _has_point(p: Vector2) -> bool:
		return p.distance_to(size / 2.0) < 32.0

	func _gui_input(e: InputEvent) -> void:
		if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT and not window.tree.is_learned(skill):
			window.try_learn(skill)
			accept_event()

	func _get_drag_data(_p: Vector2) -> Variant:
		if not skill.is_active() or not window.tree.is_learned(skill):
			return null
		var pv := Control.new()
		var s := skill
		pv.draw.connect(func() -> void:
			pv.draw_circle(Vector2.ZERO, 20, s.color)
			pv.draw_string(ThemeDB.fallback_font, Vector2(-7, 8), s.letter, HORIZONTAL_ALIGNMENT_LEFT, -1, 22))
		set_drag_preview(pv)
		return {"skill": skill}

	func _draw() -> void:
		var learned := window.tree.is_learned(skill)
		var can := window.tree.can_learn(skill) == ""
		var c := size / 2.0
		var col := skill.color if learned else (skill.color.darkened(0.5) if can else Color(0.22, 0.23, 0.28))
		if skill.kind == SkillData.Kind.PASSIVE:
			var pts := PackedVector2Array()
			for i in 6:
				pts.append(c + Vector2.from_angle(i * TAU / 6.0) * 30.0)
			draw_colored_polygon(pts, col)
		else:
			draw_circle(c, 30, col)
		var ring := UiKit.GOOD if learned else (UiKit.GOLD if can else Color(0.4, 0.4, 0.45))
		draw_arc(c, 31, 0, TAU, 32, ring, 3.0)
		var f := get_theme_default_font()
		draw_string(f, c + Vector2(-8, 9), skill.letter, HORIZONTAL_ALIGNMENT_LEFT, -1, 24, Color(1, 1, 1, 1.0 if learned or can else 0.4))
		draw_string(f, Vector2(-40, size.y + 14), skill.display_name, HORIZONTAL_ALIGNMENT_CENTER, size.x + 80, 12,
			Color(1, 1, 1, 1.0 if learned else 0.6))
