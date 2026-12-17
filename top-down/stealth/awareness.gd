class_name Awareness
extends Node2D
## Sentidos do inimigo para furtividade: cone de visão no chão, suspeita que enche
## aos poucos e audição. Estados: tranquilo, desconfiado (investiga) e alerta (persegue).
## Filho do inimigo. O dono atualiza `facing` e lê `state` e `interest`.
## O alvo (grupo "player") pode ter is_hidden() e is_crouching().

signal state_changed(state: int)

enum State { CALM, SUSPICIOUS, ALERT }
const STATE_NAMES: Array[String] = ["tranquilo", "desconfiado", "alerta"]
const EYE := Vector2(0, -6)

@export_group("Visão")
@export var sight_range: float = 120.0
@export_range(10.0, 360.0) var fov_degrees: float = 80.0
## Perto assim percebe mesmo de costas.
@export var near_range: float = 14.0
## No escuro (darkness 1), o alcance vira esta fração.
@export_range(0.0, 1.0) var dark_sight_mult: float = 0.4
## Agachado, o alcance vira esta fração.
@export_range(0.0, 1.0) var crouch_sight_mult: float = 0.75
## 0 = sala clara, 1 = escura (a fase preenche).
@export_range(0.0, 1.0) var darkness: float = 0.0
## Área do dono. Fora dela não vê nem ouve.
@export var territory: Rect2 = Rect2()

@export_group("Suspeita")
## Quanto enche por segundo vendo de perto / no limite do alcance.
@export var fill_near: float = 2.2
@export var fill_far: float = 0.5
## Quanto cai por segundo sem ver nada.
@export var decay: float = 0.12
## Acima disto fica desconfiado.
@export var suspicious_at: float = 0.25
## Sem ver por este tempo, o alerta vira desconfiança.
@export var alert_memory: float = 2.5

@export_group("Visual")
@export var show_cone: bool = true
@export var calm_color: Color = Color(1, 1, 0.7, 0.13)
@export var suspicious_color: Color = Color(1, 0.75, 0.2, 0.2)
@export var alert_color: Color = Color(1, 0.25, 0.2, 0.22)

var state: State = State.CALM
var suspicion: float = 0.0
## Para onde olha (o dono atualiza).
var facing: Vector2 = Vector2.DOWN
## Último lugar suspeito (barulho ou onde viu).
var interest: Vector2
var target: Node2D
var sees: bool = false

var _lost: float = 0.0
var _cone := PackedVector2Array()
var _cone_t: float = 0.0
var _meter: Node2D


func _ready() -> void:
	add_to_group(NoiseEvent.GROUP)
	add_to_group("awareness")
	show_behind_parent = true
	var m := CanvasItemMaterial.new()
	m.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	material = m
	_meter = Node2D.new()
	_meter.z_index = 40
	_meter.material = m
	_meter.position = Vector2(0, -26)
	_meter.draw.connect(_draw_meter)
	add_child(_meter)
	interest = global_position


func _physics_process(delta: float) -> void:
	if not is_instance_valid(target):
		target = get_tree().get_first_node_in_group("player") as Node2D
	sees = _can_see()
	if sees:
		interest = target.global_position
		var d := global_position.distance_to(target.global_position)
		var k := clampf(d / maxf(1.0, _range_for_target()), 0.0, 1.0)
		suspicion = minf(1.0, suspicion + lerpf(fill_near, fill_far, k) * delta)
		_lost = 0.0
	elif state == State.ALERT:
		_lost += delta
		if _lost > alert_memory:
			suspicion = 0.6
	else:
		suspicion = maxf(0.0, suspicion - decay * delta)
	if suspicion >= 1.0:
		_set_state(State.ALERT)
	elif suspicion >= suspicious_at:
		_set_state(State.SUSPICIOUS)
	else:
		_set_state(State.CALM)
	_cone_t -= delta
	if _cone_t <= 0.0:
		_cone_t = 0.08
		_build_cone()
	queue_redraw()
	_meter.queue_redraw()


## Barulho (chamado por NoiseEvent.make). Enche a suspeita e marca o lugar.
func hear_noise(at: Vector2, radius: float, strength: float) -> void:
	if territory.has_area() and not territory.has_point(at):
		return
	if global_position.distance_to(at) > radius:
		return
	if state != State.ALERT:
		interest = at
	suspicion = minf(1.0, maxf(suspicion, suspicious_at + 0.05) + strength * 0.5)


## Fica alerta na hora (ex.: levou um golpe).
func alert(at: Vector2) -> void:
	interest = at
	suspicion = 1.0
	_lost = 0.0
	_set_state(State.ALERT)


## Esquece (ex.: depois de perder o alvo e voltar).
func calm_down() -> void:
	suspicion = 0.0
	_set_state(State.CALM)


func _set_state(s: State) -> void:
	if s == state:
		return
	state = s
	state_changed.emit(s)


func _range_base() -> float:
	return sight_range * lerpf(1.0, dark_sight_mult, darkness)


## Alcance contra o alvo: escuro (salvo perto de luz) e agachado diminuem.
func _range_for_target() -> float:
	var r := sight_range
	if darkness > 0.0 and not _lit(target.global_position):
		r *= lerpf(1.0, dark_sight_mult, darkness)
	if target.has_method("is_crouching") and target.is_crouching():
		r *= crouch_sight_mult
	return r


func _can_see() -> bool:
	if not is_instance_valid(target):
		return false
	if target.has_method("is_hidden") and target.is_hidden():
		return false
	var tp := target.global_position
	if territory.has_area() and not territory.has_point(tp):
		return false
	var to := tp - global_position
	var d := to.length()
	if d > _range_for_target():
		return false
	if d > near_range and absf(facing.angle_to(to)) > deg_to_rad(fov_degrees) / 2.0:
		return false
	var q := PhysicsRayQueryParameters2D.create(global_position + EYE, tp + EYE, 1)
	return get_world_2d().direct_space_state.intersect_ray(q).is_empty()


## O ponto está perto de alguma tocha (grupo "lights")?
func _lit(p: Vector2) -> bool:
	for n in get_tree().get_nodes_in_group("lights"):
		var light := n.get_node_or_null("Light") as PointLight2D
		if light and light.enabled and light.texture:
			var r := light.texture.get_width() * light.texture_scale * 0.5 * 0.55
			if light.global_position.distance_to(p) <= r:
				return true
	return false


## Cone cortado pelas paredes (raios contra a camada 1).
func _build_cone() -> void:
	_cone = PackedVector2Array([Vector2.ZERO])
	if not show_cone or not is_inside_tree():
		return
	var space := get_world_2d().direct_space_state
	var r := _range_base()
	var half := deg_to_rad(fov_degrees) / 2.0
	var n := 14
	for i in n + 1:
		var dir := facing.rotated(-half + 2.0 * half * i / n)
		var to := global_position + dir * r
		var q := PhysicsRayQueryParameters2D.create(global_position, to, 1)
		var hit := space.intersect_ray(q)
		var end: Vector2 = hit.position if not hit.is_empty() else to
		_cone.append(end - global_position)


func _draw() -> void:
	if not show_cone or _cone.size() < 3:
		return
	var c := calm_color
	if state == State.SUSPICIOUS:
		c = suspicious_color
	elif state == State.ALERT:
		c = alert_color
	draw_colored_polygon(_cone, c)
	var edge := _cone.duplicate()
	edge.append(Vector2.ZERO)
	draw_polyline(edge, Color(c, minf(1.0, c.a * 2.5)), 1.0)


## Barrinha de suspeita acima da cabeça com ? ou !.
func _draw_meter() -> void:
	if suspicion <= 0.01 and state == State.CALM:
		return
	var w := 14.0
	_meter.draw_rect(Rect2(-w / 2.0 - 1, -1, w + 2, 4), Color(0, 0, 0, 0.75))
	var col := Color(1, 0.8, 0.2) if state != State.ALERT else Color(1, 0.3, 0.25)
	_meter.draw_rect(Rect2(-w / 2.0, 0, w * suspicion, 2), col)
	var font := ThemeDB.fallback_font
	var mark := "!" if state == State.ALERT else "?"
	_meter.draw_string_outline(font, Vector2(-2, -3), mark, HORIZONTAL_ALIGNMENT_LEFT, -1, 10, 3, Color.BLACK)
	_meter.draw_string(font, Vector2(-2, -3), mark, HORIZONTAL_ALIGNMENT_LEFT, -1, 10, col)
