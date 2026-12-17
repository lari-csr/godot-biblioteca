class_name TalkWindow
extends GameWindow
## Conversa simples: retrato, fala e botões de opção.
## (O sistema completo de diálogo está no projeto "dialogo".)

var _portrait: Control
var _text: RichTextLabel
var _options: VBoxContainer
var _npc: NpcData


func _init() -> void:
	super("", Vector2(640, 260))
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 16)
	body.add_child(row)
	_portrait = Control.new()
	_portrait.custom_minimum_size = Vector2(90, 90)
	_portrait.draw.connect(_draw_portrait)
	row.add_child(_portrait)
	_text = UiKit.rich("", 500)
	_text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(_text)
	_options = VBoxContainer.new()
	body.add_child(_options)


## options: [[texto, Callable], ...]
func talk(npc: NpcData, text: String, options: Array) -> void:
	_npc = npc
	set_title(npc.display_name)
	_text.text = "[font_size=17]%s[/font_size]" % text
	for c in _options.get_children():
		c.queue_free()
	for o: Array in options:
		var b := UiKit.button(o[0], o[1])
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		_options.add_child(b)
	_portrait.queue_redraw()
	if not visible:
		open()
	else:
		reset_size()


func _draw_portrait() -> void:
	if _npc == null:
		return
	_portrait.draw_rect(Rect2(Vector2.ZERO, _portrait.size), Color(0.15, 0.17, 0.25))
	_portrait.draw_set_transform(Vector2(45, 52), 0.0, Vector2(2.2, 2.2))
	PersonDrawer.draw(_portrait, _npc.skin, _npc.hair, _npc.shirt, Vector2.DOWN)
	_portrait.draw_set_transform(Vector2.ZERO)
