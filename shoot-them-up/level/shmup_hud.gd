class_name ShmupHud
extends Control
## HUD desenhado num _draw só: pontos, recorde, multiplicador, raspões, vidas,
## bombas, arma, progresso da fase, barra do chefe dividida em fases e controles.
## No modo vertical usa as faixas dos lados; no horizontal, os cantos da tela.

@export var playfield: Playfield
@export var ship: Ship
@export var score: ScoreBoard
@export var director: StageDirector
## Segundos que os controles ficam na tela no modo horizontal.
@export var controls_time := 10.0

var boss: BossShip
var debug_lines: PackedStringArray = []

const PANEL := Color(0.07, 0.06, 0.12)
const TEXT := Color(0.92, 0.92, 1.0)
const DIM := Color(0.6, 0.6, 0.75)
const CONTROLS := [
	"Setas/WASD: mover",
	"Z/J: atirar (segure)",
	"Shift/L: foco",
	"X/K: bomba",
	"F1: invencível",
	"F2: pular p/ chefe",
	"F3: colisões",
]

var _font: Font
var _msg := ""
var _msg_left := 0.0
var _warn_left := 0.0
var _t := 0.0


func _ready() -> void:
	_font = ThemeDB.fallback_font
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


## Texto no meio da tela por alguns segundos.
func show_message(text: String, time := 2.0) -> void:
	_msg = text
	_msg_left = time


## Aviso piscando antes do chefe.
func warning(time := 2.5) -> void:
	_warn_left = time


func _process(delta: float) -> void:
	_t += delta
	_msg_left -= delta
	_warn_left -= delta
	queue_redraw()


func _text(pos: Vector2, s: String, size := 10, color := TEXT, align := HORIZONTAL_ALIGNMENT_LEFT, width := -1.0) -> void:
	draw_string(_font, pos + Vector2(1, 1), s, align, width, size, Color(0, 0, 0, 0.7))
	draw_string(_font, pos, s, align, width, size, color)


func _draw() -> void:
	if playfield == null:
		return
	var fr := playfield.screen_rect()
	var vertical := playfield.direction == Playfield.Direction.VERTICAL
	if vertical:
		draw_rect(Rect2(0, 0, fr.position.x, size.y), PANEL)
		draw_rect(Rect2(fr.end.x, 0, size.x - fr.end.x, size.y), PANEL)
		draw_line(Vector2(fr.position.x, 0), Vector2(fr.position.x, size.y), Color(0.3, 0.3, 0.5), 1.0)
		draw_line(Vector2(fr.end.x, 0), Vector2(fr.end.x, size.y), Color(0.3, 0.3, 0.5), 1.0)
		_draw_status(Vector2(10, 18))
		_draw_controls(Vector2(fr.end.x + 10, 160), 1.0)
		_draw_weapon(Vector2(fr.end.x + 10, 18))
	else:
		# Fundo translúcido para ler o placar por cima do jogo.
		draw_rect(Rect2(2, 2, 200, 70), Color(0, 0, 0, 0.35))
		draw_rect(Rect2(size.x - 126, 2, 124, 62), Color(0, 0, 0, 0.35))
		_draw_status(Vector2(8, 14), true)
		_draw_weapon(Vector2(size.x - 120, 14))
		var a := clampf((controls_time - _t) / 2.0, 0.0, 1.0)
		if a > 0.0:
			_draw_controls(Vector2(8, size.y - 80), a)
	_draw_boss_bar(fr)
	_draw_center(fr)
	var y := size.y - 12.0
	for line in debug_lines:
		_text(Vector2(fr.position.x + 6, y), line, 9, Color(1, 0.4, 0.4))
		y -= 11.0


func _draw_status(p: Vector2, compact := false) -> void:
	if score:
		_text(p, "PONTOS", 9, DIM)
		_text(p + Vector2(0, 13), str(score.score), 13)
		if compact:
			_text(p + Vector2(0, 26), "x%.2f   raspões %d   recorde %d" % [score.multiplier, score.grazes, score.record], 9, DIM)
		else:
			_text(p + Vector2(0, 32), "RECORDE", 9, DIM)
			_text(p + Vector2(0, 45), str(score.record), 11)
			_text(p + Vector2(0, 66), "MULTIPLICADOR", 9, DIM)
			_text(p + Vector2(0, 80), "x%.2f" % score.multiplier, 13, Color(1, 0.85, 0.3))
			_text(p + Vector2(0, 100), "RASPÕES", 9, DIM)
			_text(p + Vector2(0, 113), str(score.grazes), 11)
	if ship:
		var y := 40.0 if compact else 138.0
		_text(p + Vector2(0, y), "VIDAS", 9, DIM)
		for i in maxi(ship.lives, 0):
			var c := p + Vector2(48 + i * 12, y - 3)
			draw_colored_polygon(PackedVector2Array([c + Vector2(0, -5), c + Vector2(4, 4), c + Vector2(-4, 4)]), Color(0.6, 0.85, 1))
		_text(p + Vector2(0, y + 14), "BOMBAS", 9, DIM)
		for i in ship.bombs:
			draw_circle(p + Vector2(52 + i * 12, y + 11), 4.0, Color(0.4, 1, 0.5))
	if director and not compact:
		_text(p + Vector2(0, 186), "FASE", 9, DIM)
		var r := Rect2(p + Vector2(0, 192), Vector2(140, 5))
		draw_rect(r, Color(0.2, 0.2, 0.3))
		draw_rect(Rect2(r.position, Vector2(r.size.x * director.progress(), r.size.y)), Color(0.6, 0.6, 1))


func _draw_weapon(p: Vector2) -> void:
	if ship == null or ship.weapon == null:
		return
	var w := ship.weapon
	_text(p, "ARMA", 9, DIM)
	_text(p + Vector2(0, 14), "%s  %s" % [w.letter, w.name], 11, w.color)
	_text(p + Vector2(0, 30), "NÍVEL", 9, DIM)
	for i in ship.max_level:
		var r := Rect2(p + Vector2(36 + i * 14, 23), Vector2(10, 6))
		draw_rect(r, Color(1, 0.4, 0.35) if i < ship.level else Color(0.25, 0.2, 0.3))
	_text(p + Vector2(0, 46), "AJUDANTES  %d/%d" % [ship.wingmen.size(), ship.max_wingmen], 9, DIM)


func _draw_controls(p: Vector2, alpha: float) -> void:
	_text(p, "CONTROLES", 9, Color(DIM, alpha))
	for i in CONTROLS.size():
		_text(p + Vector2(0, 13 + i * 12), CONTROLS[i], 9, Color(TEXT, alpha * (0.6 if i >= 4 else 0.9)))


func _draw_boss_bar(fr: Rect2) -> void:
	if not is_instance_valid(boss) or boss.state == BossShip.State.ENTER:
		return
	var n := boss.data.phases.size()
	var top := fr.position + Vector2(8, 6)
	var w := fr.size.x - 16
	_text(top + Vector2(0, 8), boss.data.name, 9)
	if boss.state != BossShip.State.DYING:
		var timer_color := Color(1, 0.3, 0.3) if boss.time_left < 5.0 else TEXT
		_text(top + Vector2(0, 8), "%.1f" % maxf(boss.time_left, 0.0), 10, timer_color, HORIZONTAL_ALIGNMENT_RIGHT, w)
	# Barra dividida: uma parte por fase. Fases vencidas ficam vazias.
	var gap := 3.0
	var seg := (w - gap * (n - 1)) / n
	for i in n:
		var r := Rect2(top + Vector2(i * (seg + gap), 12), Vector2(seg, 5))
		draw_rect(r, Color(0.2, 0.1, 0.15))
		var k := 0.0
		if i > boss.phase_index:
			k = 1.0
		elif i == boss.phase_index and boss.state == BossShip.State.FIGHT:
			k = boss.phase_ratio()
		draw_rect(Rect2(r.position, Vector2(seg * k, r.size.y)), Color(1, 0.3, 0.45))


func _draw_center(fr: Rect2) -> void:
	var c := fr.get_center()
	if _warn_left > 0.0 and int(_t * 4.0) % 2 == 0:
		draw_rect(Rect2(fr.position.x, c.y - 16, fr.size.x, 26), Color(0.6, 0.05, 0.1, 0.5))
		_text(Vector2(fr.position.x, c.y + 2), "ATENÇÃO: CHEFE", 14, Color(1, 0.8, 0.8), HORIZONTAL_ALIGNMENT_CENTER, fr.size.x)
	if _msg_left > 0.0:
		_text(Vector2(fr.position.x, c.y - 40), _msg, 12, Color(1, 1, 0.8, minf(1.0, _msg_left * 2.0)), HORIZONTAL_ALIGNMENT_CENTER, fr.size.x)
