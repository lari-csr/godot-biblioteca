class_name ResultScreen
extends Control
## Tela de resultado: pontos (contando), raspões, vidas restantes e recorde.
## Enter (ação "restart") pede para jogar de novo.

signal restart_requested

var _lines: Array = []  # [rótulo, valor, cor]
var _title := ""
var _shown_score := 0.0
var _score := 0
var _t := 0.0
var _new_record := false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false


func show_result(title: String, score: int, grazes: int, lives: int, record: int, new_record: bool) -> void:
	_title = title
	_score = score
	_shown_score = 0.0
	_new_record = new_record
	_t = 0.0
	_lines = [
		["Raspões", str(grazes)],
		["Vidas restantes", str(maxi(lives, 0))],
		["Recorde", str(record)],
	]
	visible = true


func _process(delta: float) -> void:
	if not visible:
		return
	# Tempo real: a tela funciona mesmo se o jogo estiver em câmera lenta.
	var real := delta / maxf(Engine.time_scale, 0.01)
	_t += real
	_shown_score = move_toward(_shown_score, _score, maxf(_score, 1) * real / 1.2)
	queue_redraw()
	if _t > 0.8 and Input.is_action_just_pressed("restart"):
		restart_requested.emit()


func _draw() -> void:
	var font := ThemeDB.fallback_font
	var a := clampf(_t * 3.0, 0.0, 1.0)
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.02, 0.02, 0.06, 0.8 * a))
	var w := size.x
	var y := size.y * 0.25
	draw_string(font, Vector2(0, y), _title, HORIZONTAL_ALIGNMENT_CENTER, w, 20, Color(1, 0.9, 0.5, a))
	y += 34
	draw_string(font, Vector2(0, y), "PONTOS", HORIZONTAL_ALIGNMENT_CENTER, w, 10, Color(0.7, 0.7, 0.85, a))
	draw_string(font, Vector2(0, y + 22), str(int(_shown_score)), HORIZONTAL_ALIGNMENT_CENTER, w, 20, Color(1, 1, 1, a))
	y += 50
	for i in _lines.size():
		var show := clampf((_t - 1.2 - i * 0.3) * 4.0, 0.0, 1.0)
		var l: Array = _lines[i]
		draw_string(font, Vector2(w / 2 - 110, y), l[0], HORIZONTAL_ALIGNMENT_LEFT, 120, 11, Color(0.75, 0.75, 0.9, show))
		draw_string(font, Vector2(w / 2 + 10, y), l[1], HORIZONTAL_ALIGNMENT_RIGHT, 100, 11, Color(1, 1, 1, show))
		y += 18
	if _new_record and _t > 2.2 and int(_t * 3.0) % 2 == 0:
		draw_string(font, Vector2(0, y + 10), "NOVO RECORDE!", HORIZONTAL_ALIGNMENT_CENTER, w, 14, Color(1, 0.4, 0.6))
	if _t > 0.8:
		draw_string(font, Vector2(0, size.y - 30), "Enter: jogar de novo", HORIZONTAL_ALIGNMENT_CENTER, w, 10, Color(0.8, 0.8, 0.9, a))
