extends CanvasLayer
## Tela de fim de jogo (usada para game over e vitória): "Jogar de novo" e "Menu principal".

signal play_again_pressed

@export var title := "Fim de jogo"
@export var title_color := Color.WHITE
@export var sound: AudioStream
@export var main_menu_scene := "res://ui/main_menu/main_menu.tscn"

@onready var _root: Control = $Root
@onready var _title: Label = %Title
@onready var _stats: Label = %Stats
@onready var _again: Button = %AgainButton
@onready var _menu: Button = %MenuButton


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_root.hide()
	_title.text = title
	_title.add_theme_color_override("font_color", title_color)
	_again.pressed.connect(func() -> void: play_again_pressed.emit())
	_menu.pressed.connect(func() -> void: Transition.change_scene(main_menu_scene))


## Mostra a tela e pausa o jogo. stats: texto livre (tempo, pontos, recorde...).
func open(stats: String) -> void:
	get_tree().paused = true
	_stats.text = stats
	Audio.stop_music()
	Audio.play_sfx(sound)
	_root.show()
	# Pequena animação de entrada.
	_root.modulate.a = 0.0
	create_tween().tween_property(_root, "modulate:a", 1.0, 0.4)
	_again.grab_focus()
