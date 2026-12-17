class_name StatusEffects
extends Node2D
## Efeitos de status no dono (jogador ou inimigo): dano por tempo, lentidão, congelar.
## Fica acima da cabeça e desenha os ícones. Pinta o tint_target com a cor do efeito.
## O dono lê speed_mult() e is_frozen(). O dano vai direto na Health.

signal applied(effect: StatusEffectData)
signal expired(effect: StatusEffectData)
## Um tique de dano (o dono pode piscar).
signal ticked(effect: StatusEffectData, amount: int)

@export var health: Health
## O desenho que muda de cor (ex.: Body).
@export var tint_target: CanvasItem
## Imune a estes ids (ex.: &"freeze" no chefe).
@export var immune: Array[StringName] = []
@export var show_icons: bool = true

## id -> [effect, tempo restante, tempo até o próximo tique]
var _active: Dictionary = {}
var _time: float = 0.0
## id -> tempo até poder pegar de novo
var _blocked: Dictionary = {}


func _ready() -> void:
	z_index = 45
	var m := CanvasItemMaterial.new()
	m.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	material = m


## Aplica ou renova (fica o maior tempo).
func apply(effect: StatusEffectData) -> void:
	if effect == null or effect.id in immune or _blocked.has(effect.id):
		return
	var had := _active.has(effect.id)
	if had:
		var a: Array = _active[effect.id]
		a[1] = maxf(a[1], effect.duration)
	else:
		_active[effect.id] = [effect, effect.duration, effect.tick_interval]
		applied.emit(effect)
	_update_tint()


func has(id: StringName) -> bool:
	return _active.has(id)


func clear() -> void:
	for id in _active.keys():
		expired.emit(_active[id][0])
	_active.clear()
	_blocked.clear()
	_update_tint()


func speed_mult() -> float:
	var m := 1.0
	for a: Array in _active.values():
		m *= (a[0] as StatusEffectData).speed_mult
	return m


func is_frozen() -> bool:
	for a: Array in _active.values():
		if (a[0] as StatusEffectData).freezes:
			return true
	return false


func active_effects() -> Array[StatusEffectData]:
	var out: Array[StatusEffectData] = []
	for a: Array in _active.values():
		out.append(a[0])
	return out


func _physics_process(delta: float) -> void:
	_time += delta
	for id in _blocked.keys():
		_blocked[id] -= delta
		if _blocked[id] <= 0.0:
			_blocked.erase(id)
	if _active.is_empty():
		return
	for id in _active.keys():
		var a: Array = _active[id]
		var e: StatusEffectData = a[0]
		a[1] -= delta
		if e.damage > 0:
			a[2] -= delta
			if a[2] <= 0.0:
				a[2] += e.tick_interval
				if health and not health.is_dead():
					health.damage(e.damage)
					ticked.emit(e, e.damage)
		if a[1] <= 0.0:
			_active.erase(id)
			if e.reapply_delay > 0.0:
				_blocked[id] = e.reapply_delay
			expired.emit(e)
			_update_tint()
	if not _active.is_empty():
		_update_tint()
	queue_redraw()


func _update_tint() -> void:
	if not tint_target:
		return
	if _active.is_empty():
		tint_target.modulate = Color.WHITE
		queue_redraw()
		return
	var c := Color.WHITE
	for a: Array in _active.values():
		var e: StatusEffectData = a[0]
		var k := e.tint
		if e.id == &"burn":
			k *= 0.6 + 0.4 * sin(_time * 20.0)
		c = c.lerp(e.color, k)
	tint_target.modulate = Color(c.r, c.g, c.b, tint_target.modulate.a)


func _draw() -> void:
	if not show_icons or _active.is_empty():
		return
	var n := _active.size()
	var x := -(n - 1) * 5.0
	for a: Array in _active.values():
		var e: StatusEffectData = a[0]
		draw_icon(self, e, Vector2(x, 0))
		# tempo restante: barrinha embaixo
		var k := clampf(float(a[1]) / e.duration, 0.0, 1.0)
		draw_rect(Rect2(x - 4, 5, 8, 1), Color(0, 0, 0, 0.6))
		draw_rect(Rect2(x - 4, 5, 8 * k, 1), e.color)
		x += 10.0


## Ícone pequeno (8 px) de um efeito. Também usado pelo HUD.
static func draw_icon(ci: CanvasItem, e: StatusEffectData, at: Vector2) -> void:
	ci.draw_rect(Rect2(at - Vector2(4.5, 4.5), Vector2(9, 9)), Color(0, 0, 0, 0.75))
	var c := e.color
	match e.id:
		&"poison":
			ci.draw_colored_polygon(PackedVector2Array([at + Vector2(0, -3.5), at + Vector2(2.5, 0.5),
				at + Vector2(0, 3), at + Vector2(-2.5, 0.5)]), c)
		&"burn":
			ci.draw_colored_polygon(PackedVector2Array([at + Vector2(-2.5, 3), at + Vector2(-2, -0.5),
				at + Vector2(0, -3.5), at + Vector2(2, -0.5), at + Vector2(2.5, 3)]), c)
			ci.draw_rect(Rect2(at + Vector2(-0.5, 0), Vector2(1, 2.5)), Color(1, 0.95, 0.6))
		&"slow":
			for i in 2:
				var o := at + Vector2(-1.5 + i * 2.5, 0)
				ci.draw_polyline(PackedVector2Array([o + Vector2(-1.5, -2.5), o + Vector2(1, 0), o + Vector2(-1.5, 2.5)]), c, 1.0)
		&"freeze":
			for i in 3:
				var d := Vector2.from_angle(PI / 3.0 * i) * 3.5
				ci.draw_line(at - d, at + d, c, 1.0)
		_:
			ci.draw_circle(at, 3.0, c)
