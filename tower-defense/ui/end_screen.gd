class_name EndScreen
extends Control
## Tela de fim: vitória ou derrota, estrelas e botões.

signal restart_pressed
signal next_pressed
signal menu_pressed

var _title: Label
var _stars: Label
var _info: Label
var _next: Button


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.6)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(dim)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	var p := UiKit.panel(28)
	center.add_child(p)
	var box := VBoxContainer.new()
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 12)
	p.add_child(box)
	_title = UiKit.label("", 40, UiKit.GOLD)
	_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(_title)
	_stars = UiKit.label("", 56, UiKit.GOLD)
	_stars.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(_stars)
	_info = UiKit.label("", 17, UiKit.TEXT_DIM)
	_info.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(_info)
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 10)
	box.add_child(row)
	row.add_child(UiKit.button("Jogar de novo", func() -> void: restart_pressed.emit(), 17))
	_next = UiKit.button("Próxima fase", func() -> void: next_pressed.emit(), 17)
	row.add_child(_next)
	row.add_child(UiKit.button("Menu", func() -> void: menu_pressed.emit(), 17))
	hide()


func show_result(won: bool, stars: int, lives: int, max_lives: int, has_next: bool) -> void:
	_title.text = "Vitória!" if won else "Derrota"
	_title.add_theme_color_override("font_color", UiKit.GOLD if won else UiKit.BAD)
	_stars.text = "★".repeat(stars) + "☆".repeat(3 - stars)
	_info.text = "Vidas: %d/%d" % [lives, max_lives] if won else "A base caiu. Tente outras torres!"
	_next.visible = won and has_next
	show()
