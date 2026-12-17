class_name Hand
extends Node2D
## Mão em leque. Cuida de passar o mouse, arrastar, mirar e do controle.
## Não sabe as regras: pergunta can_play e avisa play_requested.
## A origem do nó é o centro da carta do meio, em repouso.

## Pediu para jogar a carta na área (ou no alvo). Quem ouve decide e chama remove_card.
signal play_requested(card: CardView, zone: DropZone)
## Tentou pegar uma carta que não pode ser jogada.
signal play_refused(card: CardView)
signal hovered_changed(card: CardView)
signal changed

@export var card_scene: PackedScene = preload("res://card/card_view.tscn")
@export var max_cards: int = 10
## Largura máxima do leque.
@export var width: float = 720.0
## Distância máxima entre cartas.
@export var spacing: float = 115.0
## Giro por carta (graus).
@export var fan_angle: float = 3.5
## Curva do leque (quanto as pontas descem).
@export var arc: float = 5.0
@export var hover_raise: float = 120.0
@export var hover_scale: float = 1.35
## Cartas com alvo: acima desta altura (em relação à mão) vira mira.
@export var aim_height: float = 130.0
## Onde a carta fica enquanto mira (relativo à mão).
@export var aim_spot: Vector2 = Vector2(0, -170)
@export var arrow: TargetArrow
@export var input_enabled: bool = true

var cards: Array[CardView] = []
## Áreas e alvos onde dá para soltar.
var zones: Array[DropZone] = []
## Função (CardData) -> bool. Vazia: tudo pode.
var can_play: Callable = Callable()
var hovered: CardView
var held: CardView
var aiming: bool = false

var _pad: bool = false
var _pad_zone: int = 0
var _grab_offset: Vector2


func _ready() -> void:
	if not arrow:
		arrow = TargetArrow.new()
		arrow.z_index = 300
		add_child(arrow)
	arrow.visible = false


# --- Cartas ---

func is_full() -> bool:
	return cards.size() >= max_cards


## Põe uma carta na mão. from_global: de onde ela vem voando.
## Devolve a CardView (ou null se a mão está cheia).
func add_card(data: CardData, from_global: Vector2 = Vector2.INF, face_down_first: bool = true) -> CardView:
	if is_full():
		return null
	var cv := card_scene.instantiate() as CardView
	cv.data = data
	add_child(cv)
	if from_global != Vector2.INF:
		cv.snap(to_local(from_global), 0.0, Vector2.ONE * 0.5)
		if face_down_first:
			cv.face_up = false
			cv.flip(true, 0.3)
	else:
		cv.snap(Vector2(0, 0))
	cards.append(cv)
	layout()
	update_playable()
	changed.emit()
	return cv


## Tira a carta da mão (sem apagar). Quem chamou cuida dela.
func remove_card(cv: CardView) -> void:
	if not cv in cards:
		return
	cards.erase(cv)
	if hovered == cv:
		_set_hovered(null)
	if held == cv:
		_release()
	cv.dragging = false
	cv.hovered = false
	layout()
	changed.emit()


## Liga brilho e escurece conforme can_play.
func update_playable() -> void:
	for cv in cards:
		var ok: bool = not can_play.is_valid() or can_play.call(cv.data)
		cv.playable = ok
		cv.glow = ok and input_enabled


## Recalcula o leque.
func layout() -> void:
	var n := cards.size()
	if n == 0:
		return
	var step := minf(spacing, width / maxf(n - 1, 1))
	var hi := cards.find(hovered)
	for i in n:
		var cv := cards[i]
		var off := i - (n - 1) / 2.0
		var pos := Vector2(off * step, off * off * arc)
		var rot := deg_to_rad(off * fan_angle)
		var s := Vector2.ONE
		cv.z_index = i
		if hi >= 0 and i != hi:
			# Vizinhos abrem espaço.
			pos.x += signf(i - hi) * 40.0 / maxf(absf(i - hi), 1.0)
		if cv == held and aiming:
			pos = aim_spot
			rot = 0.0
			s = Vector2.ONE * 1.1
			cv.z_index = 100
		elif i == hi:
			pos.y = -hover_raise
			rot = 0.0
			s = Vector2.ONE * hover_scale
			cv.z_index = 50
		if cv == held:
			cv.z_index = 100
		cv.target_position = pos
		cv.target_rotation = rot
		cv.target_scale = s


# --- Entrada ---

func _process(_delta: float) -> void:
	if not input_enabled:
		return
	var mouse := get_global_mouse_position()
	if held:
		if not _pad:
			_update_mouse_drag(mouse)
	elif not _pad:
		_set_hovered(_card_at(mouse))


func _unhandled_input(event: InputEvent) -> void:
	if not input_enabled:
		return
	if event is InputEventMouseMotion and (event as InputEventMouseMotion).relative.length() > 2.0:
		if _pad and not held:
			_pad = false
	var mb := event as InputEventMouseButton
	if mb:
		if mb.button_index == MOUSE_BUTTON_LEFT:
			if mb.pressed and not held and hovered:
				_pad = false
				_grab(hovered)
				get_viewport().set_input_as_handled()
			elif not mb.pressed and held and not _pad:
				_drop_mouse(get_global_mouse_position())
				get_viewport().set_input_as_handled()
		elif mb.button_index == MOUSE_BUTTON_RIGHT and mb.pressed and held:
			_release()
			get_viewport().set_input_as_handled()
		return
	# Controle e teclado.
	if event.is_action_pressed("nav_left") or event.is_action_pressed("nav_right"):
		var d := -1 if event.is_action_pressed("nav_left") else 1
		_pad = true
		if held:
			_cycle_zone(d)
		elif not cards.is_empty():
			var i := cards.find(hovered)
			i = clampi(i + d, 0, cards.size() - 1) if i >= 0 else (0 if d > 0 else cards.size() - 1)
			_set_hovered(cards[i])
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("confirm"):
		if held and _pad:
			var zs := _valid_zones(held.data)
			if not zs.is_empty():
				_request(held, zs[_pad_zone % zs.size()])
			get_viewport().set_input_as_handled()
		elif hovered:
			_pad = true
			_grab(hovered)
			get_viewport().set_input_as_handled()
	elif event.is_action_pressed("cancel") and held:
		_release()
		get_viewport().set_input_as_handled()


func _grab(cv: CardView) -> void:
	if can_play.is_valid() and not can_play.call(cv.data):
		cv.shake()
		play_refused.emit(cv)
		return
	var zs := _valid_zones(cv.data)
	if _pad and zs.is_empty():
		cv.shake()
		play_refused.emit(cv)
		return
	held = cv
	_grab_offset = cv.position - to_local(get_global_mouse_position())
	if _pad:
		# No controle: a carta vai para a mira e o primeiro alvo/área já fica marcado.
		aiming = true
		_pad_zone = 0
		_show_pad_zone()
	else:
		cv.dragging = true
	for z in zs:
		z.active = true
	layout()


## Solta sem jogar: volta para a mão.
func _release() -> void:
	if held:
		held.dragging = false
	held = null
	aiming = false
	arrow.visible = false
	for z in zones:
		z.active = false
		z.highlighted = false
	layout()


func _update_mouse_drag(mouse: Vector2) -> void:
	var local := to_local(mouse)
	if held.data.needs_target():
		var want_aim := local.y < -aim_height
		if want_aim != aiming:
			aiming = want_aim
			held.dragging = not aiming
			layout()
		if aiming:
			var z := _zone_at(mouse, held.data)
			_highlight(z)
			arrow.show_arrow(to_local(held.global_position + Vector2(0, -CardView.SIZE.y * 0.6)), local, z != null)
			return
		arrow.visible = false
		_highlight(null)
	held.position = local + _grab_offset
	held.target_position = held.position
	_highlight(_zone_at(held.global_position, held.data) if not held.data.needs_target() else null)


func _drop_mouse(mouse: Vector2) -> void:
	var z: DropZone = null
	if held.data.needs_target():
		z = _zone_at(mouse, held.data) if aiming else null
	else:
		z = _zone_at(held.global_position, held.data)
		if not z:
			z = _zone_at(mouse, held.data)
	if z:
		_request(held, z)
	else:
		_release()


func _request(cv: CardView, z: DropZone) -> void:
	_release()
	play_requested.emit(cv, z)
	z.card_dropped.emit(cv)


func _cycle_zone(d: int) -> void:
	var zs := _valid_zones(held.data)
	if zs.is_empty():
		return
	_pad_zone = posmod(_pad_zone + d, zs.size())
	_show_pad_zone()


func _show_pad_zone() -> void:
	var zs := _valid_zones(held.data)
	if zs.is_empty():
		return
	var z := zs[_pad_zone % zs.size()]
	_highlight(z)
	if held.data.needs_target():
		arrow.show_arrow(aim_spot + Vector2(0, -CardView.SIZE.y * 0.6), to_local(z.global_position), true)
	else:
		arrow.visible = false


func _highlight(z: DropZone) -> void:
	for other in zones:
		other.highlighted = other == z


func _valid_zones(data: CardData) -> Array[DropZone]:
	var out: Array[DropZone] = []
	for z in zones:
		if is_instance_valid(z) and z.accepts(data):
			out.append(z)
	return out


func _zone_at(global_point: Vector2, data: CardData) -> DropZone:
	for z in _valid_zones(data):
		if z.contains(global_point):
			return z
	return null


func _card_at(global_point: Vector2) -> CardView:
	# A que já está levantada continua enquanto o mouse estiver nela.
	if hovered and hovered.contains(global_point):
		return hovered
	var best: CardView = null
	for cv in cards:
		if cv.contains(global_point) and (best == null or cv.z_index > best.z_index):
			best = cv
	return best


func _set_hovered(cv: CardView) -> void:
	if cv == hovered:
		return
	if hovered and is_instance_valid(hovered):
		hovered.hovered = false
	hovered = cv
	if cv:
		cv.hovered = true
	layout()
	hovered_changed.emit(cv)
