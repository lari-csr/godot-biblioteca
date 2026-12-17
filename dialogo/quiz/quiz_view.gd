class_name QuizView
extends Control
## Tela do quiz: pergunta, alternativas, tempo, certo/errado com explicação,
## pontos e tela final com revisão das erradas. Mouse, teclado (1-4) e controle.

signal answered(right: bool)
signal finished(score: int, total: int)
signal menu_requested

@export_file("*.json") var quiz_path: String = ""
## Substitui o tempo do JSON (-1 = usar o do JSON, 0 = sem tempo).
@export var time_override: float = -1.0
## 0 = embaralha diferente a cada vez.
@export var shuffle_seed: int = 0

var quiz := Quiz.new()
var waiting_next: bool = false

var _title: Label
var _counter: Label
var _score: Label
var _timer: ProgressBar
var _question: RichTextLabel
var _buttons: Array[Button] = []
var _feedback: RichTextLabel
var _next: Button
var _end: Control
var _time_left: float = 0.0
var _limit: float = 0.0


func _ready() -> void:
	size = get_viewport_rect().size
	_build()
	if quiz_path != "":
		start()


func start() -> void:
	quiz.start(quiz_path, shuffle_seed)
	_limit = quiz.time_limit() if time_override < 0.0 else time_override
	_title.text = Settings.pick(quiz.data.get("title", "Quiz"))
	_end.visible = false
	_show_question()


func _build() -> void:
	_title = _label(Vector2(0, 24), Vector2(1280, 40), 30, HORIZONTAL_ALIGNMENT_CENTER)
	_counter = _label(Vector2(140, 84), Vector2(500, 30), 18, HORIZONTAL_ALIGNMENT_LEFT)
	_score = _label(Vector2(640, 84), Vector2(500, 30), 18, HORIZONTAL_ALIGNMENT_RIGHT)
	_timer = ProgressBar.new()
	_timer.show_percentage = false
	_timer.position = Vector2(140, 118)
	_timer.size = Vector2(1000, 12)
	var fill := StyleBoxFlat.new()
	fill.bg_color = Color(0.4, 0.8, 1)
	_timer.add_theme_stylebox_override("fill", fill)
	add_child(_timer)
	_question = RichTextLabel.new()
	_question.bbcode_enabled = true
	_question.fit_content = true
	_question.position = Vector2(140, 150)
	_question.size = Vector2(1000, 90)
	_question.add_theme_font_size_override("normal_font_size", 28)
	_question.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_question)
	for i in 4:
		var b := Button.new()
		b.position = Vector2(240, 260 + i * 66)
		b.size = Vector2(800, 54)
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.add_theme_font_size_override("font_size", 22)
		b.pressed.connect(choose.bind(i))
		add_child(b)
		_buttons.append(b)
	_feedback = RichTextLabel.new()
	_feedback.bbcode_enabled = true
	_feedback.position = Vector2(240, 532)
	_feedback.size = Vector2(800, 100)
	_feedback.add_theme_font_size_override("normal_font_size", 19)
	_feedback.add_theme_font_size_override("bold_font_size", 22)
	_feedback.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_feedback)
	_next = Button.new()
	_next.text = "BTN_NEXT"
	_next.position = Vector2(560, 640)
	_next.size = Vector2(160, 44)
	_next.add_theme_font_size_override("font_size", 20)
	_next.pressed.connect(next_question)
	add_child(_next)
	var hint := _label(Vector2(0, 692), Vector2(1280, 20), 13, HORIZONTAL_ALIGNMENT_CENTER)
	hint.text = "QUIZ_HINT"
	hint.modulate.a = 0.6
	_end = Control.new()
	_end.size = size
	_end.visible = false
	add_child(_end)


func _label(pos: Vector2, size2: Vector2, font_size: int, align: HorizontalAlignment) -> Label:
	var l := Label.new()
	l.position = pos
	l.size = size2
	l.horizontal_alignment = align
	l.add_theme_font_size_override("font_size", font_size)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(l)
	return l


func _show_question() -> void:
	var q := quiz.current()
	waiting_next = false
	_counter.text = tr("QUIZ_QUESTION") % [quiz.index + 1, quiz.count()]
	_score.text = tr("QUIZ_SCORE") % quiz.score
	_question.text = Settings.pick(q.q)
	var opts: Array = q.options
	for i in _buttons.size():
		var b := _buttons[i]
		b.visible = i < opts.size()
		if b.visible:
			b.text = "%d. %s" % [i + 1, Settings.pick(opts[i])]
			b.disabled = false
			b.remove_theme_stylebox_override("disabled")
			b.remove_theme_color_override("font_disabled_color")
	_feedback.text = ""
	_next.visible = false
	_time_left = _limit
	_timer.visible = _limit > 0.0
	_timer.value = 100.0
	_buttons[0].grab_focus()


## Responde a alternativa i (-1 = tempo acabou).
func choose(i: int) -> void:
	if waiting_next or quiz.is_finished():
		return
	waiting_next = true
	var q := quiz.current()
	var right := quiz.answer(i)
	var correct := int(q.correct)
	for k in _buttons.size():
		var b := _buttons[k]
		b.disabled = true
		var c := Color(0, 0, 0, 0)
		if k == correct:
			c = Color(0.2, 0.6, 0.3)
		elif k == i:
			c = Color(0.7, 0.2, 0.2)
		if c.a > 0.0:
			var sb := StyleBoxFlat.new()
			sb.bg_color = c
			sb.set_corner_radius_all(4)
			b.add_theme_stylebox_override("disabled", sb)
			b.add_theme_color_override("font_disabled_color", Color.WHITE)
	var head := tr("QUIZ_RIGHT") if right else (tr("QUIZ_TIMEOUT") if i < 0 else tr("QUIZ_WRONG"))
	var color := "#7dff9a" if right else "#ff8a7a"
	_feedback.text = "[b][color=%s]%s[/color][/b]  %s" % [color, head, Settings.pick(q.explain)]
	_score.text = tr("QUIZ_SCORE") % quiz.score
	_timer.visible = false
	_next.visible = true
	_next.grab_focus()
	answered.emit(right)


func next_question() -> void:
	if not waiting_next:
		return
	quiz.next()
	if quiz.is_finished():
		_show_end()
	else:
		_show_question()


func _show_end() -> void:
	for c in _end.get_children():
		c.queue_free()
	for b in _buttons:
		b.visible = false
	_next.visible = false
	_feedback.text = ""
	_question.text = ""
	_timer.visible = false
	_counter.text = ""
	_score.text = ""
	_title.text = ""
	_end.visible = true
	var bg := ColorRect.new()
	bg.color = Color(0.1, 0.1, 0.15, 0.97)
	bg.size = size
	_end.add_child(bg)
	var t := Label.new()
	t.text = tr("QUIZ_END")
	t.position = Vector2(0, 30)
	t.size = Vector2(1280, 40)
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	t.add_theme_font_size_override("font_size", 34)
	_end.add_child(t)
	var s := Label.new()
	s.text = tr("QUIZ_RESULT") % [quiz.score, quiz.count()]
	s.position = Vector2(0, 80)
	s.size = Vector2(1280, 30)
	s.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	s.add_theme_font_size_override("font_size", 22)
	_end.add_child(s)
	var review := RichTextLabel.new()
	review.bbcode_enabled = true
	review.position = Vector2(190, 130)
	review.size = Vector2(900, 480)
	review.add_theme_font_size_override("normal_font_size", 18)
	review.add_theme_font_size_override("bold_font_size", 19)
	var wrong := quiz.wrong_results()
	var txt := "[b]%s[/b]\n\n" % tr("QUIZ_REVIEW")
	if wrong.is_empty():
		txt += tr("QUIZ_PERFECT")
	for r in wrong:
		var chosen := Settings.pick(r.chosen) if r.chosen != null else tr("QUIZ_NO_ANSWER")
		txt += "[b]%s[/b]\n" % Settings.pick(r.q)
		txt += "[color=#ff8a7a]%s[/color]\n" % (tr("QUIZ_YOUR") % chosen)
		txt += "[color=#7dff9a]%s[/color]\n" % (tr("QUIZ_ANSWER") % Settings.pick(r.correct))
		txt += "[i]%s[/i]\n\n" % Settings.pick(r.explain)
	review.text = txt
	_end.add_child(review)
	var again := Button.new()
	again.text = "BTN_AGAIN"
	again.position = Vector2(440, 630)
	again.size = Vector2(180, 44)
	again.pressed.connect(start)
	_end.add_child(again)
	var menu := Button.new()
	menu.text = "BTN_MENU"
	menu.position = Vector2(660, 630)
	menu.size = Vector2(180, 44)
	menu.pressed.connect(func() -> void: menu_requested.emit())
	_end.add_child(menu)
	again.grab_focus()
	finished.emit(quiz.score, quiz.count())


func _process(delta: float) -> void:
	if _limit > 0.0 and not waiting_next and not quiz.is_finished() and not _end.visible:
		_time_left -= delta
		_timer.value = maxf(0.0, _time_left / _limit) * 100.0
		if _time_left <= 0.0:
			choose(-1)


func _unhandled_input(event: InputEvent) -> void:
	var k := event as InputEventKey
	if k and k.pressed and not waiting_next and k.keycode >= KEY_1 and k.keycode <= KEY_4:
		choose(k.keycode - KEY_1)
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("cancel"):
		menu_requested.emit()
