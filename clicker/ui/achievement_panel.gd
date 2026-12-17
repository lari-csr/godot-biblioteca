class_name AchievementPanel
extends VBoxContainer
## Lista de conquistas com barra de progresso.

@export var tracker: AchievementTracker

var _header: Label
var _cards: Array[Control] = []
var _t: float = 0.0


func _ready() -> void:
	_header = Label.new()
	add_child(_header)
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(scroll)
	var list := VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(list)
	for a in tracker.achievements:
		var card := Control.new()
		card.custom_minimum_size = Vector2(0, 52)
		card.tooltip_text = a.description
		card.draw.connect(_draw_card.bind(card, a))
		list.add_child(card)
		_cards.append(card)
	refresh()


func _process(delta: float) -> void:
	_t += delta
	if _t >= 0.5 and is_visible_in_tree():
		_t = 0.0
		refresh()


func refresh() -> void:
	var bonus := tracker.unlocked_count() * tracker.economy.config.achievement_bonus * 100.0
	_header.text = "%d de %d conquistas  ·  bônus +%s%% em tudo" % [
		tracker.unlocked_count(), tracker.achievements.size(), NumberFormat.small(bonus, 1)]
	for c in _cards:
		c.queue_redraw()


func _draw_card(card: Control, a: AchievementData) -> void:
	var done := tracker.is_unlocked(a)
	var font := card.get_theme_default_font()
	var w := card.size.x
	card.draw_rect(Rect2(0, 2, w, 48), Color(0.13, 0.14, 0.22) if done else Color(0.1, 0.1, 0.15))
	# troféu
	var col := a.color if done else Color(0.3, 0.3, 0.35)
	var c := Vector2(26, 26)
	card.draw_colored_polygon(PackedVector2Array([c + Vector2(-11, -12), c + Vector2(11, -12),
		c + Vector2(7, 2), c + Vector2(-7, 2)]), col)
	card.draw_rect(Rect2(c + Vector2(-2, 2), Vector2(4, 6)), col)
	card.draw_rect(Rect2(c + Vector2(-8, 8), Vector2(16, 4)), col)
	var white := Color(1, 1, 1, 1.0 if done else 0.55)
	card.draw_string(font, Vector2(50, 21), a.display_name, HORIZONTAL_ALIGNMENT_LEFT, w - 60, 16, white)
	card.draw_string(font, Vector2(50, 39), a.description, HORIZONTAL_ALIGNMENT_LEFT, w - 60, 12, Color(0.75, 0.78, 0.9, white.a))
	if not done:
		var p := tracker.progress(a)
		card.draw_rect(Rect2(50, 44, w - 60, 3), Color(1, 1, 1, 0.1))
		card.draw_rect(Rect2(50, 44, (w - 60) * p, 3), Color(0.55, 0.85, 1.0, 0.8))
