class_name Fighter
extends Node2D
## Quem luta: vida, escudo e (no inimigo) a próxima ação visível.
## Os efeitos das cartas chamam take_damage, heal e add_block.

signal damaged(amount: int, blocked: int)
signal healed(amount: int)
signal block_changed(block: int)
signal died

@export var display_name: String = "Lutador"
@export var max_health: int = 50
@export var body_color: Color = Color(0.4, 0.6, 0.9)
## Altura do corpo desenhado (a base fica na origem).
@export var body_height: float = 150.0
@export var is_enemy: bool = false

var health: int = 50
var block: int = 0
## Próxima ação: {"icon": "attack"/"block"/"heal"/"buff", "value": n, "text": "..."}.
var intent: Dictionary = {}:
	set(v):
		intent = v
		queue_redraw()

var _hit: float = 0.0
var _time: float = 0.0


func _ready() -> void:
	health = max_health


func is_dead() -> bool:
	return health <= 0


func take_damage(amount: int) -> void:
	if is_dead():
		return
	var blocked := mini(block, amount)
	block -= blocked
	var dmg := amount - blocked
	health = maxi(0, health - dmg)
	_hit = 1.0
	if blocked > 0:
		block_changed.emit(block)
	damaged.emit(dmg, blocked)
	queue_redraw()
	if health == 0:
		died.emit()


func heal(amount: int) -> void:
	if is_dead():
		return
	var before := health
	health = mini(max_health, health + amount)
	healed.emit(health - before)
	queue_redraw()


func add_block(amount: int) -> void:
	block += amount
	block_changed.emit(block)
	queue_redraw()


## Escudo some no começo do turno de quem tem.
func reset_block() -> void:
	if block > 0:
		block = 0
		block_changed.emit(block)
		queue_redraw()


## Ponto no meio do corpo (para números e mira).
func center() -> Vector2:
	return global_position + Vector2(0, -body_height / 2.0)


func _process(delta: float) -> void:
	_time += delta
	if _hit > 0.0:
		_hit = maxf(0.0, _hit - delta * 3.0)
	queue_redraw()


func _draw() -> void:
	var h := body_height
	var w := h * 0.6
	var bob := sin(_time * 2.5) * 3.0
	var shake := Vector2(sin(_time * 70.0) * 8.0 * _hit, 0)
	var col := body_color.lerp(Color.WHITE, _hit * 0.7)
	if is_dead():
		col = Color(0.3, 0.3, 0.3)
	draw_set_transform(shake)
	# Sombra.
	draw_set_transform(shake, 0.0, Vector2(1, 0.25))
	draw_circle(Vector2.ZERO, w * 0.6, Color(0, 0, 0, 0.35))
	draw_set_transform(shake)
	# Corpo.
	var top := -h + bob
	if is_enemy:
		var pts := PackedVector2Array([Vector2(-w * 0.55, 0), Vector2(-w * 0.6, top + h * 0.35), Vector2(-w * 0.35, top + h * 0.05),
			Vector2(-w * 0.2, top - h * 0.08), Vector2(0, top + h * 0.05), Vector2(w * 0.2, top - h * 0.08), Vector2(w * 0.35, top + h * 0.05),
			Vector2(w * 0.6, top + h * 0.35), Vector2(w * 0.55, 0)])
		draw_colored_polygon(pts, col)
		draw_circle(Vector2(-w * 0.2, top + h * 0.3), 8, Color(1, 0.9, 0.3))
		draw_circle(Vector2(w * 0.2, top + h * 0.3), 8, Color(1, 0.9, 0.3))
		draw_circle(Vector2(-w * 0.2, top + h * 0.3), 3, Color.BLACK)
		draw_circle(Vector2(w * 0.2, top + h * 0.3), 3, Color.BLACK)
		draw_colored_polygon(PackedVector2Array([Vector2(-w * 0.25, top + h * 0.5), Vector2(w * 0.25, top + h * 0.5), Vector2(0, top + h * 0.6)]), col.darkened(0.5))
	else:
		draw_rect(Rect2(-w * 0.35, top + h * 0.3, w * 0.7, h * 0.7 - bob), col)
		draw_circle(Vector2(0, top + h * 0.18), h * 0.17, Color(0.95, 0.8, 0.65))
		draw_circle(Vector2(h * 0.06, top + h * 0.16), 3, Color.BLACK)
		draw_rect(Rect2(-w * 0.38, top + h * 0.0, w * 0.76, h * 0.07), col.darkened(0.4))
	draw_set_transform(Vector2.ZERO)
	_draw_bar()
	if is_enemy and not intent.is_empty() and not is_dead():
		_draw_intent(Vector2(0, -h - 40))


func _draw_bar() -> void:
	var font := ThemeDB.fallback_font
	var bw := 150.0
	var r := Rect2(-bw / 2.0, 14, bw, 16)
	draw_rect(r.grow(2), Color(0, 0, 0, 0.7))
	draw_rect(r, Color(0.3, 0.08, 0.08))
	draw_rect(Rect2(r.position, Vector2(bw * float(health) / max_health, r.size.y)), Color(0.85, 0.2, 0.2))
	if block > 0:
		draw_rect(r.grow(2), Color(0.4, 0.7, 1.0), false, 2.0)
	var t := "%d/%d" % [health, max_health]
	draw_string_outline(font, Vector2(r.position.x, r.position.y + 13), t, HORIZONTAL_ALIGNMENT_CENTER, bw, 13, 3, Color.BLACK)
	draw_string(font, Vector2(r.position.x, r.position.y + 13), t, HORIZONTAL_ALIGNMENT_CENTER, bw, 13, Color.WHITE)
	draw_string_outline(font, Vector2(-100, 50), display_name, HORIZONTAL_ALIGNMENT_CENTER, 200, 15, 4, Color.BLACK)
	draw_string(font, Vector2(-100, 50), display_name, HORIZONTAL_ALIGNMENT_CENTER, 200, 15, Color.WHITE)
	if block > 0:
		# Escudo com o número.
		var c := Vector2(-bw / 2.0 - 16, 22)
		CardArt.draw(self, CardArt.Icon.SHIELD, Rect2(c - Vector2(18, 18), Vector2(36, 36)), Color(0.35, 0.6, 0.95))
		draw_string_outline(font, c + Vector2(-20, 6), str(block), HORIZONTAL_ALIGNMENT_CENTER, 40, 15, 4, Color.BLACK)
		draw_string(font, c + Vector2(-20, 6), str(block), HORIZONTAL_ALIGNMENT_CENTER, 40, 15, Color.WHITE)


func _draw_intent(c: Vector2) -> void:
	var font := ThemeDB.fallback_font
	var icon := CardArt.Icon.SWORD
	var col := Color(0.9, 0.3, 0.25)
	match intent.get("icon", ""):
		"block":
			icon = CardArt.Icon.SHIELD
			col = Color(0.35, 0.6, 0.95)
		"heal":
			icon = CardArt.Icon.HEART
			col = Color(0.4, 0.85, 0.4)
		"buff":
			icon = CardArt.Icon.STAR
			col = Color(1, 0.85, 0.3)
	var float_y := sin(_time * 3.0) * 3.0
	c.y += float_y
	draw_circle(c, 24, Color(0, 0, 0, 0.55))
	CardArt.draw(self, icon, Rect2(c - Vector2(20, 20), Vector2(40, 40)), col)
	var v := str(intent.get("value", ""))
	draw_string_outline(font, c + Vector2(28, 8), v, HORIZONTAL_ALIGNMENT_LEFT, -1, 22, 5, Color.BLACK)
	draw_string(font, c + Vector2(28, 8), v, HORIZONTAL_ALIGNMENT_LEFT, -1, 22, Color.WHITE)
	var t: String = intent.get("text", "")
	if t != "":
		draw_string_outline(font, c + Vector2(-100, -30), t, HORIZONTAL_ALIGNMENT_CENTER, 200, 13, 4, Color.BLACK)
		draw_string(font, c + Vector2(-100, -30), t, HORIZONTAL_ALIGNMENT_CENTER, 200, 13, Color(1, 0.95, 0.8))
