class_name OptionsPanel
extends VBoxContainer
## Opções: notação dos números, som, salvar e apagar tudo.

signal notation_changed(notation: int)
signal sound_toggled(on: bool)
signal save_requested
signal reset_requested

var _notation: OptionButton
var _sound: CheckButton
var save_info: Label


func _ready() -> void:
	add_theme_constant_override("separation", 12)
	var l := Label.new()
	l.text = "Números"
	add_child(l)
	_notation = OptionButton.new()
	_notation.add_item("Nomes (1,5 mil · 2,3 mi · 4,1 bi)")
	_notation.add_item("Científica (1,50e3 · 2,30e6)")
	_notation.focus_mode = Control.FOCUS_NONE
	_notation.item_selected.connect(func(i: int) -> void: notation_changed.emit(i))
	add_child(_notation)
	_sound = CheckButton.new()
	_sound.text = "Som"
	_sound.button_pressed = true
	_sound.focus_mode = Control.FOCUS_NONE
	_sound.toggled.connect(func(on: bool) -> void: sound_toggled.emit(on))
	add_child(_sound)
	var save := Button.new()
	save.text = "Salvar agora"
	save.focus_mode = Control.FOCUS_NONE
	save.pressed.connect(func() -> void: save_requested.emit())
	add_child(save)
	save_info = Label.new()
	save_info.modulate = Color(1, 1, 1, 0.6)
	add_child(save_info)
	var spacer := Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	add_child(spacer)
	var reset := Button.new()
	reset.text = "Apagar todo o progresso"
	reset.focus_mode = Control.FOCUS_NONE
	reset.add_theme_color_override("font_color", Color(1, 0.55, 0.5))
	add_child(reset)
	var confirm := ConfirmationDialog.new()
	confirm.title = "Apagar tudo?"
	confirm.dialog_text = "Apaga pontos, prestígio, conquistas e estatísticas.\nNão dá para desfazer."
	confirm.ok_button_text = "Apagar"
	confirm.cancel_button_text = "Cancelar"
	confirm.confirmed.connect(func() -> void: reset_requested.emit())
	add_child(confirm)
	reset.pressed.connect(func() -> void: confirm.popup_centered())


func set_values(notation: int, sound: bool) -> void:
	_notation.select(notation)
	_sound.set_pressed_no_signal(sound)
