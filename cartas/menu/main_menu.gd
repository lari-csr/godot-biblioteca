extends Control
## Menu com as três demos. Funciona com mouse, teclado e controle.

@export_file("*.tscn") var battle_scene: String = "res://demos/battle/battle.tscn"
@export_file("*.tscn") var compare_scene: String = "res://demos/compare/compare.tscn"
@export_file("*.tscn") var builder_scene: String = "res://demos/deck_builder/deck_builder.tscn"


func _ready() -> void:
	var bg := ColorRect.new()
	bg.color = Color(0.12, 0.11, 0.16)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	_label("Cartas", 40, 110)
	var first := _button("Batalha", 230, battle_scene)
	_button("Comparar atributos", 290, compare_scene)
	_button("Montar baralho", 350, builder_scene)
	if OS.get_name() != "Web":
		var q := _button("Sair", 410, "")
		q.pressed.connect(func() -> void: get_tree().quit())
	var deck := "Batalha usa o baralho salvo (%d cartas)." % SavedDeck.load_cards().size() if SavedDeck.exists() else "Batalha usa o baralho inicial (monte o seu em \"Montar baralho\")."
	_label(deck, 14, 490)
	_label("Mouse, teclado (setas, Enter, Esc) ou controle", 13, 660)
	first.grab_focus()


func _button(text: String, y: float, scene: String) -> Button:
	var b := Button.new()
	b.text = text
	b.position = Vector2(490, y)
	b.size = Vector2(300, 46)
	b.add_theme_font_size_override("font_size", 20)
	if scene != "":
		b.pressed.connect(func() -> void:
			Sfx.play("select")
			get_tree().change_scene_to_file(scene))
	add_child(b)
	return b


func _label(text: String, font_size: int, y: float) -> void:
	var l := Label.new()
	l.text = text
	l.position = Vector2(0, y)
	l.size = Vector2(1280, font_size + 20)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", font_size)
	add_child(l)
