extends Control
## Menu inicial: novo jogo, continuar (se houver save) e sair.
## Usa os autoloads SaveGame e Sfx.

@export_file("*.tscn") var game_scene := "res://level/test_level.tscn"

var _continue: Button
var _note: Label


func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	get_tree().paused = false
	var bg := ColorRect.new()
	bg.color = Color(0.13, 0.17, 0.25)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	var v := MenuUI.panel(self, "3D básico")
	var first := MenuUI.button(v, "Novo jogo", _new_game)
	_continue = MenuUI.button(v, "Continuar", _continue_game)
	MenuUI.button(v, "Apagar save", _delete_save)
	if not OS.has_feature("web"):
		MenuUI.button(v, "Sair", func() -> void: get_tree().quit())
	_note = MenuUI.note(v, "")
	MenuUI.note(v, "Setas / analógico: escolher    Enter / A: confirmar")
	for b in v.get_children():
		if b is Button:
			(b as Button).focus_entered.connect(func() -> void: Sfx.play(&"menu_move"))
	_refresh()
	(_continue if not _continue.disabled else first).grab_focus.call_deferred()


func _refresh() -> void:
	_continue.disabled = not SaveGame.has_save()
	_note.text = "Tem um jogo salvo." if SaveGame.has_save() else "Nenhum jogo salvo ainda."


func _new_game() -> void:
	Sfx.play(&"menu_ok")
	SaveGame.pending = {}
	get_tree().change_scene_to_file.call_deferred(game_scene)


func _continue_game() -> void:
	Sfx.play(&"menu_ok")
	if not SaveGame.continue_game():
		_note.text = "Não deu para ler o save."


func _delete_save() -> void:
	SaveGame.delete()
	Sfx.play(&"drop")
	_refresh()
