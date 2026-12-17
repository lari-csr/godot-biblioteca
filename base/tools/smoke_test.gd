extends SceneTree
# Teste rápido em headless: godot --headless --path . -s res://tools/smoke_test.gd

var fails := 0

func check(cond: bool, msg: String) -> void:
	print(("OK   " if cond else "FAIL ") + msg)
	if not cond:
		fails += 1

func frames(n: int) -> void:
	for i in n:
		await physics_frame

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var save: Node = root.get_node("Save")
	var transition: Node = root.get_node("Transition")
	# Guarda os recordes reais para restaurar no fim.
	var records_backup := FileAccess.get_file_as_bytes(save.RECORDS_PATH)
	save.delete_save()

	# Configurações: buses separados, salvar e carregar (restaura o arquivo real no fim)
	var settings: Node = root.get_node("Settings")
	var settings_backup := FileAccess.get_file_as_bytes(settings.PATH)
	var old_music: float = settings.music_volume
	var old_sfx: float = settings.sfx_volume
	settings.set_music_volume(0.3)
	settings.set_sfx_volume(0.6)
	var audio: Node = root.get_node("Audio")
	check(is_equal_approx(snappedf(audio.get_volume(&"Music"), 0.01), 0.3) and is_equal_approx(snappedf(audio.get_volume(&"SFX"), 0.01), 0.6), "volumes separados por bus")
	var fresh: Node = load("res://autoloads/settings/settings.gd").new()
	root.add_child(fresh) # _ready lê o arquivo, como ao abrir o jogo
	check(is_equal_approx(fresh.music_volume, 0.3) and is_equal_approx(fresh.sfx_volume, 0.6), "volumes carregados do arquivo")
	fresh.free()
	if settings_backup.is_empty():
		DirAccess.remove_absolute(settings.PATH)
	else:
		FileAccess.open(settings.PATH, FileAccess.WRITE).store_buffer(settings_backup)
	settings.music_volume = old_music
	settings.sfx_volume = old_sfx
	settings.apply()

	change_scene_to_file("res://game/level/level.tscn")
	await frames(5)
	var lvl: Node2D = current_scene
	check(lvl.name == "Level", "fase carregou")
	var player: CharacterBody2D = lvl.get_node("Player")

	# Pausa congela o jogo, mas o menu continua respondendo
	lvl.pause_menu.pause()
	var t0: float = lvl.stopwatch.elapsed
	await frames(10)
	check(paused and is_equal_approx(lvl.stopwatch.elapsed, t0), "pausa congela o jogo")
	check(not player.can_process() and lvl.pause_menu.can_process(), "menu de pausa ativo com o jogo parado")
	check(lvl.get_viewport().gui_get_focus_owner() == lvl.pause_menu.get_node("%ResumeButton"), "foco no Continuar ao pausar")
	lvl.pause_menu.get_node("%ResumeButton").pressed.emit()
	await frames(2)
	check(not paused, "Continuar despausa")

	# Moeda
	var coin: Area2D = lvl.get_node("Coins/Coin1")
	player.teleport(coin.global_position)
	await frames(6)
	check(lvl.score.score == 10, "moeda soma pontos (%d)" % lvl.score.score)

	# Gema -> inventário
	player.teleport(lvl.get_node("Items/Gem1").global_position)
	await frames(6)
	check(lvl.inventory.has_item(&"gem"), "gema no inventário")
	check(lvl.hud.inventory_bar.get_child_count() == 1, "barra de inventário mostra 1 slot")

	# Porta trancada
	player.teleport(lvl.get_node("Goal").global_position + Vector2(0, -30))
	await frames(6)
	check(not lvl._ended, "porta trancada sem chave")

	# Checkpoint salva
	player.teleport(lvl.get_node("Checkpoints/Checkpoint1").global_position + Vector2(0, -30))
	await frames(6)
	check(save.has_save(), "checkpoint salvou")

	# Espinho tira vida e volta ao checkpoint
	player.teleport(lvl.get_node("Hazards/Spikes1").global_position + Vector2(0, -10))
	await frames(6)
	check(lvl.lives == 2, "espinho tira vida (%d)" % lvl.lives)
	var hearts: Hearts = lvl.hud.get_node("%Hearts")
	var full_count := 0
	for r: TextureRect in hearts.get_children():
		if r.texture == hearts.full_texture:
			full_count += 1
	check(hearts.get_child_count() == 3 and full_count == 2, "HUD mostra 2 de 3 corações")
	check(player.global_position.distance_to(lvl._respawn) < 40, "voltou ao checkpoint")

	# Carregar
	var score_saved: int = lvl.score.score
	lvl._on_load_requested()
	await transition.finished
	await frames(3)
	lvl = current_scene
	player = lvl.get_node("Player")
	check(lvl.score.score == score_saved, "load restaurou pontos (%d)" % lvl.score.score)
	check(lvl.inventory.has_item(&"gem"), "load restaurou inventário")
	check(lvl.get_node_or_null("Coins/Coin1") == null, "load removeu moeda já pega")
	check(lvl.get_node("Checkpoints/Checkpoint1").is_active, "load reativou checkpoint")

	# Chave + porta = vitória
	player.teleport(lvl.get_node("Items/Key").global_position)
	await frames(6)
	player.teleport(lvl.get_node("Goal").global_position + Vector2(0, -30))
	await frames(6)
	check(lvl._ended and paused, "vitória com a chave")
	check(lvl.get_node("VictoryScreen/Root").visible, "tela de vitória visível")
	check(not save.has_save(), "save apagado no fim")

	# Jogar de novo -> game over por quedas
	lvl.get_node("VictoryScreen").play_again_pressed.emit()
	await transition.finished
	await frames(3)
	lvl = current_scene
	player = lvl.get_node("Player")
	check(not paused and lvl.lives == 3, "jogar de novo reinicia")
	for i in 3:
		player.teleport(Vector2(1000, 1000))
		await frames(3)
	check(lvl.get_node("GameOverScreen/Root").visible, "game over após 3 quedas")

	# Menu principal
	change_scene_to_file("res://ui/main_menu/main_menu.tscn")
	await frames(5)
	check(current_scene.get_node("%ContinueButton").disabled, "Continuar desativado sem save")
	check(current_scene.get_viewport().gui_get_focus_owner() == current_scene.get_node("%NewButton"), "foco inicial no Novo jogo")

	# Hover: botão cresce e volta
	var new_btn: Button = current_scene.get_node("%NewButton")
	new_btn.mouse_entered.emit()
	await frames(15)
	check(new_btn.scale.x > 1.01, "hover aumenta o botão (%.2f)" % new_btn.scale.x)
	new_btn.mouse_exited.emit()
	await frames(15)
	check(is_equal_approx(new_btn.scale.x, 1.0), "botão volta ao tamanho normal")

	# Sair pede confirmação; Esc cancela e devolve o foco
	var quit_btn: Button = current_scene.get_node("%QuitButton")
	var confirm: CanvasLayer = current_scene.get_node("QuitConfirm")
	quit_btn.grab_focus()
	quit_btn.pressed.emit()
	await frames(2)
	check(confirm.is_open(), "Sair abre o \"tem certeza?\"")
	check(current_scene.get_viewport().gui_get_focus_owner() == confirm.get_node("%NoButton"), "foco começa no Não")
	var esc := InputEventAction.new()
	esc.action = &"ui_cancel"
	esc.pressed = true
	Input.parse_input_event(esc)
	await frames(3)
	check(not confirm.is_open(), "Esc fecha a confirmação sem sair")
	check(current_scene.get_viewport().gui_get_focus_owner() == quit_btn, "foco volta para o Sair")

	if records_backup.is_empty():
		DirAccess.remove_absolute(save.RECORDS_PATH)
	else:
		FileAccess.open(save.RECORDS_PATH, FileAccess.WRITE).store_buffer(records_backup)
	print("Falhas: %d" % fails)
	quit(1 if fails else 0)
