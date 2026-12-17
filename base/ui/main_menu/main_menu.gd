extends Control
## Menu inicial: Novo jogo, Continuar, Como jogar, Opções, Créditos, Sair.

@export_file("*.tscn") var game_scene := "res://game/level/level.tscn"
@export_file("*.tscn") var how_to_play_scene := "res://ui/info_screen/how_to_play.tscn"
@export_file("*.tscn") var credits_scene := "res://ui/info_screen/credits.tscn"
@export var music: AudioStream

@onready var _new: Button = %NewButton
@onready var _continue: Button = %ContinueButton
@onready var _how: Button = %HowButton
@onready var _options_btn: Button = %OptionsButton
@onready var _credits: Button = %CreditsButton
@onready var _quit: Button = %QuitButton
@onready var _record: Label = %Record
@onready var _buttons: Control = %Buttons
@onready var _options: Control = $OptionsMenu
@onready var _quit_confirm: CanvasLayer = $QuitConfirm


func _ready() -> void:
	Audio.play_music(music)
	_continue.disabled = not Save.has_save()
	_quit.visible = not OS.has_feature("web") # no navegador não dá para fechar
	var best: int = Save.get_record("best_score", 0)
	var best_time: float = Save.get_record("best_time", 0.0)
	_record.text = "Recorde: %d pontos  |  Melhor tempo: %s" % [best, Stopwatch.format_time(best_time)] if best > 0 else ""

	_new.pressed.connect(_on_new)
	_continue.pressed.connect(_on_continue)
	_how.pressed.connect(Transition.change_scene.bind(how_to_play_scene))
	_options_btn.pressed.connect(_open_options)
	_credits.pressed.connect(Transition.change_scene.bind(credits_scene))
	_quit.pressed.connect(_quit_confirm.open)
	_quit_confirm.confirmed.connect(get_tree().quit)
	_options.closed.connect(_on_options_closed)
	_new.grab_focus()


func _on_new() -> void:
	Save.load_requested = false
	Transition.change_scene(game_scene)


func _on_continue() -> void:
	Save.load_requested = true
	Transition.change_scene(game_scene)


func _open_options() -> void:
	_buttons.hide()
	_options.open()


func _on_options_closed() -> void:
	_buttons.show()
	_options_btn.grab_focus()
