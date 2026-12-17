extends Control
## Painel de opções (volumes e tela cheia). Usado no menu inicial e na pausa.
## Abra com open(); emite "closed" ao voltar (botão Voltar ou ui_cancel).

signal closed

@export var sfx_preview: AudioStream ## Toca ao mexer no volume dos efeitos.

@onready var _music: HSlider = %MusicSlider
@onready var _sfx: HSlider = %SfxSlider
@onready var _fullscreen: Button = %FullscreenButton
@onready var _back: Button = %BackButton


func _ready() -> void:
	hide()
	_fullscreen.visible = not OS.has_feature("mobile")
	_music.value_changed.connect(Settings.set_music_volume)
	_sfx.value_changed.connect(_on_sfx_changed)
	_fullscreen.toggled.connect(_on_fullscreen_toggled)
	# F11 com o painel aberto: o botão acompanha.
	Settings.fullscreen_changed.connect(func(on: bool) -> void:
		_fullscreen.set_pressed_no_signal(on)
		_update_fullscreen_text())
	_back.pressed.connect(close)


func open() -> void:
	# set_value_no_signal evita salvar/tocar som só por abrir o painel.
	_music.set_value_no_signal(Settings.music_volume)
	_sfx.set_value_no_signal(Settings.sfx_volume)
	_fullscreen.set_pressed_no_signal(Settings.fullscreen)
	_update_fullscreen_text()
	show()
	_music.grab_focus()


func close() -> void:
	hide()
	closed.emit()


func _unhandled_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		close()


func _on_sfx_changed(v: float) -> void:
	Settings.set_sfx_volume(v)
	Audio.play_sfx(sfx_preview)


func _on_fullscreen_toggled(on: bool) -> void:
	Settings.set_fullscreen(on)
	_update_fullscreen_text()


func _update_fullscreen_text() -> void:
	_fullscreen.text = "Tela cheia: %s" % ("Sim" if _fullscreen.button_pressed else "Não")
