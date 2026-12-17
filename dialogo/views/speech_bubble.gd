class_name SpeechBubble
extends DialogueView
## Balão sobre a cabeça de quem fala (alternativa à caixa).
## Fica numa CanvasLayer e segue o Node2D do personagem que está falando.

## Personagens no mapa: {"ana": nó Node2D}. Quem fala ganha o balão.
var speakers: Dictionary = {}
## Se quem fala não está em speakers, o balão fica em cima deste.
@export var default_target: Node2D
## Altura acima da posição do personagem.
@export var head_offset: float = 60.0
@export var max_width: float = 380.0
@export var bubble_color: Color = Color(0.98, 0.97, 0.92)

var _target: Node2D
var _name: Label
var _box := Rect2()


func _build() -> void:
	font_size = 18
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_name = Label.new()
	_name.add_theme_font_size_override("font_size", 15)
	_name.add_theme_constant_override("outline_size", 4)
	_name.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.8))
	add_child(_name)
	label = _make_label()
	label.add_theme_color_override("default_color", Color(0.12, 0.1, 0.1))
	label.fit_content = true
	add_child(label)
	choices_box = VBoxContainer.new()
	choices_box.add_theme_constant_override("separation", 4)
	add_child(choices_box)
	timer_bar = _make_timer_bar()
	add_child(timer_bar)


func _present_line(l: DialogueLine) -> void:
	_target = speakers.get(l.who, default_target)
	_name.text = l.display_name
	_name.add_theme_color_override("font_color", l.name_color)
	# Largura pelo tamanho do texto (até max_width).
	var font := label.get_theme_font("normal_font")
	var plain := TextParser.strip_tags(TextParser.parse(l.text).bbcode)
	var w := minf(max_width, font.get_string_size(plain, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x + 8)
	label.size = Vector2(maxf(w, 80), 0)
	label.custom_minimum_size.x = label.size.x


func _process(delta: float) -> void:
	super._process(delta)
	if not visible:
		return
	var anchor := Vector2(640, 300)
	if _target and is_instance_valid(_target):
		anchor = _target.get_global_transform_with_canvas().origin + Vector2(0, -head_offset)
	var pad := Vector2(14, 10)
	var content := label.size
	if choices_box.visible:
		content.x = maxf(content.x, choices_box.get_combined_minimum_size().x)
		content.y += choices_box.get_combined_minimum_size().y + 8
	var size2 := content + pad * 2
	var pos := anchor - Vector2(size2.x / 2.0, size2.y + 16)
	pos.x = clampf(pos.x, 8, 1272 - size2.x)
	pos.y = maxf(pos.y, 30)
	_box = Rect2(pos, size2)
	label.position = pos + pad
	_name.position = pos + Vector2(6, -22)
	choices_box.position = pos + pad + Vector2(0, label.size.y + 8)
	choices_box.size.x = content.x
	timer_bar.position = pos + Vector2(10, size2.y + 4)
	timer_bar.size = Vector2(size2.x - 20, 8)
	_tail = anchor
	queue_redraw()


var _tail := Vector2.ZERO


func _draw() -> void:
	if _box.size == Vector2.ZERO:
		return
	var sb := StyleBoxFlat.new()
	sb.bg_color = bubble_color
	sb.border_color = Color(0.1, 0.1, 0.1)
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(12)
	var tx := clampf(_tail.x, _box.position.x + 20, _box.end.x - 20)
	var tail := PackedVector2Array([Vector2(tx - 10, _box.end.y - 2), Vector2(tx + 10, _box.end.y - 2), Vector2(tx, _box.end.y + 14)])
	draw_colored_polygon(PackedVector2Array([tail[0] + Vector2(-2, 0), tail[1] + Vector2(2, 0), tail[2] + Vector2(0, 3)]), Color(0.1, 0.1, 0.1))
	draw_style_box(sb, _box)
	draw_colored_polygon(tail, bubble_color)
	if not label.is_typing() and runner and not runner.waiting_choice:
		draw_string(ThemeDB.fallback_font, _box.end - Vector2(18, 6), "▼", HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color(0.3, 0.3, 0.3))
