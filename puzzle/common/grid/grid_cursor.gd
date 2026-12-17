class_name GridCursor
extends Node2D
## Cursor de grade para teclado e controle (setas/analógico + confirmar),
## que também entende o mouse (passar por cima e clicar).
## Avisa com activated(cell) e alt_activated(cell) (botão direito / Q / X).

signal activated(cell: Vector2i)
signal alt_activated(cell: Vector2i)
signal moved(cell: Vector2i)

@export var color: Color = Color(1, 0.9, 0.4)
@export var enabled: bool = true
## Responde às setas (desligue em jogos que usam as setas para outra coisa).
@export var use_keys: bool = true
## Responde ao mouse.
@export var use_mouse: bool = true

var grid: Grid:
	set(value):
		grid = value
		cell = Vector2i.ZERO
		queue_redraw()
var cell: Vector2i = Vector2i.ZERO
## Fica escondido enquanto se usa o mouse.
var _visible_by_keys: bool = false
var _time: float = 0.0


func _ready() -> void:
	z_index = 50


func set_cell(c: Vector2i) -> void:
	if grid and grid.in_bounds(c) and c != cell:
		cell = c
		moved.emit(cell)
	queue_redraw()


func _process(delta: float) -> void:
	_time += delta
	if _visible_by_keys:
		queue_redraw()


func _unhandled_input(event: InputEvent) -> void:
	if not enabled or not grid or not is_visible_in_tree():
		return
	if use_mouse and event is InputEventMouseMotion:
		var c := grid.pos_to_cell(get_local_mouse_position())
		if grid.in_bounds(c):
			_visible_by_keys = false
			set_cell(c)
		return
	if use_mouse and event is InputEventMouseButton and event.pressed:
		var mb := event as InputEventMouseButton
		var c := grid.pos_to_cell(get_local_mouse_position())
		if not grid.in_bounds(c):
			return
		_visible_by_keys = false
		set_cell(c)
		if mb.button_index == MOUSE_BUTTON_LEFT:
			get_viewport().set_input_as_handled()
			activated.emit(c)
		elif mb.button_index == MOUSE_BUTTON_RIGHT:
			get_viewport().set_input_as_handled()
			alt_activated.emit(c)
		return
	if not use_keys:
		return
	var d := Vector2i.ZERO
	if event.is_action_pressed("move_left", true):
		d = Grid.LEFT
	elif event.is_action_pressed("move_right", true):
		d = Grid.RIGHT
	elif event.is_action_pressed("move_up", true):
		d = Grid.UP
	elif event.is_action_pressed("move_down", true):
		d = Grid.DOWN
	if d != Vector2i.ZERO:
		get_viewport().set_input_as_handled()
		_visible_by_keys = true
		set_cell(Vector2i(clampi(cell.x + d.x, 0, grid.size.x - 1), clampi(cell.y + d.y, 0, grid.size.y - 1)))
	elif event.is_action_pressed("accept"):
		get_viewport().set_input_as_handled()
		_visible_by_keys = true
		activated.emit(cell)
	elif event.is_action_pressed("rotate_back"):
		get_viewport().set_input_as_handled()
		_visible_by_keys = true
		alt_activated.emit(cell)


func _draw() -> void:
	if not grid or not _visible_by_keys or not enabled:
		return
	var r := grid.cell_rect(cell).grow(1.0 + sin(_time * 8.0))
	draw_rect(r, Color.BLACK, false, 3.0)
	draw_rect(r, color, false, 1.5)
