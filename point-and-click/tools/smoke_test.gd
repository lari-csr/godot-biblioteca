extends SceneTree
## Teste rápido de tudo. Rodar:
## godot --headless --path . -s res://tools/smoke_test.gd

const ESC := "res://demos/escape_room/"

var fails := 0
var adv: Adventure


func _initialize() -> void:
	_run()


func check(ok: bool, what: String) -> void:
	print(("ok    " if ok else "FALHA ") + what)
	if not ok:
		fails += 1


func wait(sec: float) -> void:
	await create_timer(sec).timeout


func item(id: String) -> ItemData:
	return load(ESC + "items/" + id + ".tres")


func hs(name: String) -> Hotspot:
	return adv.active_room().find_child(name, true, false) as Hotspot


func click_hs(name: String) -> void:
	var h := hs(name)
	check(h != null and h.is_visible_in_tree(), "hotspot visível: " + name)
	if h:
		adv.click(h.center(), false)


func _run() -> void:
	await process_frame
	await _test_walk()
	await _test_escape()
	await _test_continue()
	await _test_hidden()
	print("\n%s (%d falhas)" % ["TUDO OK" if fails == 0 else "COM FALHAS", fails])
	quit(1 if fails > 0 else 0)


func _test_walk() -> void:
	var room := (load(ESC + "rooms/escritorio.tscn") as PackedScene).instantiate() as Room
	root.add_child(room)
	await process_frame
	var path := room.walk_area.find_path(Vector2(60, 230), Vector2(260, 230))
	check(path.size() >= 2, "caminho desvia da mesa (%d pontos)" % path.size())
	var ch := AdventureCharacter.new()
	root.add_child(ch)
	ch.walk_area = room.walk_area
	ch.far_y = room.far_y
	ch.near_y = room.near_y
	ch.far_scale = room.far_scale
	ch.place(Vector2(300, 300))
	var near := ch.scale.y
	ch.place(Vector2(300, 216))
	check(ch.scale.y < near, "personagem menor no fundo")
	ch.queue_free()
	room.queue_free()
	await process_frame


func _test_escape() -> void:
	var scene := load(ESC + "escape_room.tscn") as PackedScene
	adv = scene.instantiate() as Adventure
	adv.use_character = false
	adv.save_path = "user://test_adventure.cfg"
	root.add_child(adv)
	await process_frame
	check(adv.room.room_name == "Escritório", "começa no escritório")
	var st := adv.state

	# Cursor e nome ao passar o mouse.
	adv._update_hover(hs("Gato").center())
	check(adv.cursor.mode == AdventureCursor.Mode.TALK and adv.cursor.label == "Gato", "cursor de falar + nome")
	check(hs("Gato").hovered, "objeto ganha contorno")
	adv._update_hover(hs("Porta").center())
	check(adv.cursor.mode == AdventureCursor.Mode.USE, "cursor de usar")

	# Gaveta trancada; olhar (direito).
	click_hs("Gaveta")
	check(adv.say_box.text.contains("trancada"), "gaveta trancada")
	adv.click(hs("Poster").center(), true)
	check(adv.say_box.text.contains("farol"), "clique direito olha")

	# Debug.
	adv.set_debug(true)
	check(hs("Gaveta").show_debug, "F1 mostra áreas")
	adv.set_debug(false)

	# Biblioteca: vaso -> chave.
	click_hs("SaidaBiblioteca")
	await wait(0.8)
	check(adv.room.room_name == "Biblioteca", "foi para a biblioteca")
	click_hs("Vaso")
	check(st.has_item(item("chave")), "pegou a chave")
	click_hs("Vaso")
	check(adv.say_box.text.contains("vazio"), "vaso lembra que está vazio")
	# Relógio (close + diário).
	click_hs("Relogio")
	check(adv.closeup != null and adv.closeup.room_name == "Relógio", "close do relógio")
	click_hs("Mostrador")
	check(st.journal.size() == 1, "pista no diário")
	adv.close_closeup()
	check(adv.closeup == null, "voltou do close")

	# Item errado.
	adv.select_item(item("chave"))
	click_hs("Livros")
	check(adv.say_box.text == "Isso não serve aqui.", "resposta de item errado")

	# Escritório: chave na gaveta.
	click_hs("SaidaEscritório")
	await wait(0.8)
	adv.select_item(item("chave"))
	click_hs("Gaveta")
	check(st.has_flag("gaveta_aberta") and not st.has_item(item("chave")), "chave abriu a gaveta e sumiu")
	check(adv.closeup != null, "abriu o close da gaveta")
	click_hs("Lanterna")
	click_hs("BilheteA")
	check(st.has_item(item("lanterna")) and st.has_item(item("bilhete_a")), "pegou lanterna e bilhete A")
	check(hs("Lanterna") == null or not hs("Lanterna").is_visible_in_tree(), "lanterna sumiu da gaveta")
	adv.close_closeup()

	# Depósito: pilhas, combinar, canto escuro.
	click_hs("SaidaDepósito")
	await wait(0.8)
	check(adv.room.room_name == "Depósito", "foi para o depósito")
	adv.select_item(item("lanterna"))
	click_hs("Canto")
	check(adv.say_box.text.contains("sem pilha"), "lanterna sem pilha no canto")
	click_hs("CaixaFerramentas")
	click_hs("Pilhas")
	adv.close_closeup()
	check(not adv.combine(item("pilhas"), item("bilhete_a")), "combinação que não existe")
	check(adv.combine(item("lanterna"), item("pilhas")), "lanterna + pilhas")
	check(st.has_item(item("lanterna_acesa")) and not st.has_item(item("pilhas")), "virou lanterna acesa")
	adv.select_item(item("lanterna_acesa"))
	click_hs("Canto")
	check(st.has_item(item("bilhete_b")), "achou o bilhete B")
	check(not adv.room.find_child("Escuro", true, false).visible, "canto ficou claro")

	# Sala lembra o que mudou.
	click_hs("SaidaEscritório")
	await wait(0.8)
	click_hs("SaidaDepósito")
	await wait(0.8)
	check(not adv.room.find_child("Escuro", true, false).visible, "depósito lembrou do canto claro")
	click_hs("SaidaEscritório")
	await wait(0.8)

	# Bilhete.
	check(adv.combine(item("bilhete_a"), item("bilhete_b")), "juntou o bilhete")
	adv.look_item(item("bilhete"))
	check(st.journal.size() == 2, "bilhete foi para o diário")
	check(FileAccess.file_exists("user://test_adventure.cfg"), "progresso salvo")

	# Cadeado.
	click_hs("Porta")
	var kp := adv.closeup as Keypad
	check(kp != null, "abriu o cadeado")
	kp.try_open()
	check(not st.has_flag("porta_destrancada"), "senha errada não abre")
	for i in 4:
		var n := [0, 8, 2, 5][i] as int
		for k in n:
			adv.click(kp.wheel_rect(i).get_center() - Vector2(0, 8), false)
	check(kp.entered() == "0825", "senha digitada com cliques")
	adv.click(kp.open_rect().get_center(), false)
	check(st.has_flag("porta_destrancada") and adv.closeup == null, "cadeado abriu e fechou o close")
	var ended := [false]
	adv.ended.connect(func(_t: String) -> void: ended[0] = true)
	click_hs("Porta")
	check(ended[0], "escapou (fim)")
	adv.queue_free()
	await process_frame


func _test_continue() -> void:
	# Salva no meio e continua.
	var scene := load(ESC + "escape_room.tscn") as PackedScene
	adv = scene.instantiate() as Adventure
	adv.use_character = false
	adv.save_path = "user://test_adventure.cfg"
	root.add_child(adv)
	await process_frame
	adv.run(load(ESC + "rooms/biblioteca.tscn").instantiate().find_child("Vaso", true, false).data.on_interact[0])
	adv.change_room(ESC + "rooms/biblioteca.tscn", "direita")
	await wait(0.8)
	adv.queue_free()
	await process_frame
	Adventure.continue_requested = true
	adv = scene.instantiate() as Adventure
	adv.use_character = false
	adv.save_path = "user://test_adventure.cfg"
	root.add_child(adv)
	await process_frame
	check(adv.room.room_name == "Biblioteca", "continuar: volta na sala certa")
	check(adv.state.has_item(item("chave")) and adv.state.has_flag("chave_pega"), "continuar: itens e variáveis")
	adv.state.delete_save()
	adv.queue_free()
	await process_frame


func _test_hidden() -> void:
	var scene := load("res://demos/hidden_objects/hidden_objects.tscn") as PackedScene
	var g1 := scene.instantiate() as HiddenObjectGame
	root.add_child(g1)
	await process_frame
	check(g1.targets.size() == 10, "10 objetos")
	var pos1: Array[Vector2] = []
	for t in g1.targets:
		pos1.append(t.global_position)
	g1.queue_free()
	var g := scene.instantiate() as HiddenObjectGame
	root.add_child(g)
	await process_frame
	var same := true
	for i in g.targets.size():
		same = same and g.targets[i].global_position == pos1[i]
	check(not same, "posições sorteadas mudam")

	# Clique errado e penalidade.
	var empty := Vector2(-1, -1)
	for x in range(20, 620, 10):
		var p := Vector2(x, 25)
		var free := true
		for t in g.targets:
			free = free and not t.hit(p)
		if free:
			empty = p
			break
	for i in g.wrong_limit - 1:
		g.click(empty)
	check(g.penalty_left == 0.0, "sem penalidade antes do limite")
	g.click(empty)
	check(g.penalty_left > 0.0, "penalidade depois de %d erros" % g.wrong_limit)
	check(g.click(g.targets[0].global_position) == null, "na penalidade não clica")
	g.penalty_left = 0.0

	# Dica.
	var h := g.use_hint()
	check(h != null and g.use_hint() == null, "dica com tempo de espera")
	await wait(0.3)
	check(h.glow > 0.0, "objeto brilha")

	# Silhuetas.
	g.toggle_silhouettes()
	check(g.list.silhouettes, "troca para silhuetas")

	# Acha tudo.
	var done := [false]
	g.completed.connect(func(_t: float) -> void: done[0] = true)
	for k in 5:
		for t in g.targets:
			if not t.found:
				g.click(t.global_position)
	check(g.remaining() == 0 and done[0], "achou os 10")
	await wait(0.8)
	check(g.list.found.size() == 10, "lista toda riscada")
	g.set_debug(true)
	check(g.targets[0].show_debug, "F1 mostra objetos")
	g.queue_free()
	await process_frame
