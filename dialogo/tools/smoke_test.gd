extends SceneTree
## Teste rápido de tudo. Rodar:
## godot --headless --path . -s res://tools/smoke_test.gd

const VN := "res://data/dialogues/vn.json"
var fails := 0


func _initialize() -> void:
	_run()


func check(ok: bool, what: String) -> void:
	print(("ok    " if ok else "FALHA ") + what)
	if not ok:
		fails += 1


func wait(sec: float) -> void:
	await create_timer(sec).timeout


func _run() -> void:
	await process_frame
	Settings.language = "pt"
	Settings.apply()
	_test_text()
	_test_state()
	_test_runner()
	await _test_typewriter()
	await _test_box()
	await _test_npc()
	await _test_quiz()
	await _test_language()
	print("\n%s (%d falhas)" % ["TUDO OK" if fails == 0 else "COM FALHAS", fails])
	quit(1 if fails > 0 else 0)


func _test_text() -> void:
	var r := TextParser.parse("Oi[wait=0.5], [shake]{nome}[/shake]![p=1]", {"nome": "Lia"})
	check(r.bbcode == "Oi, [shake]Lia[/shake]!", "pausas saem do texto e variável entra")
	check(r.pauses.get(2) == 0.5 and r.pauses.get(8) == 1.0, "posição das pausas")
	check(TextParser.strip_tags("[color=red]a[/color]b") == "ab", "tirar tags")
	check(Settings.pick({"pt": "oi", "en": "hi"}) == "oi" and Settings.pick("x") == "x", "texto no idioma")


func _test_state() -> void:
	var s := DialogueState.new()
	s.apply_set({"pontos": "+2", "nome": "Lia", "ok": true})
	s.apply_set({"pontos": "-1"})
	check(s.vars.pontos == 1, "set soma e subtrai")
	s.add_affinity("ana", 3)
	s.current_file = "f"
	s.visit("f:a")
	check(s.check("pontos == 1 and ok"), "condição com variáveis")
	check(s.check("affinity(\"ana\") >= 3") and not s.check("affinity(\"beto\") > 0"), "condição com afinidade")
	check(s.check("visits(\"a\") == 1") and s.check("visits(\"b\") == 0"), "condição com visitas")
	check(s.check("not inexistente") and not s.check("inexistente > 0"), "variável que não existe vale 0")
	check(s.check("nome == \"Lia\"") and s.check("has(\"nome\")"), "textos e has()")


## Joga a visual novel pelo runner (sem visual). picks: índices das escolhas.
func _play_vn(picks: Array, timeout_at: int = -1) -> Dictionary:
	var r := DialogueRunner.new()
	r.characters.assign([load("res://data/characters/ana.tres"), load("res://data/characters/beto.tres")])
	root.add_child(r)
	var out := {"ending": "", "lines": 0, "choices": [], "ended": false}
	var step := [0]
	r.line_started.connect(func(_l: DialogueLine) -> void: out.lines += 1)
	r.choices_started.connect(func(o: Array[Dictionary], t: float) -> void: out.choices.append([o.size(), t]))
	r.event_triggered.connect(func(n: String, a: Array) -> void:
		if n == "ending":
			out.ending = a[0])
	r.ended.connect(func() -> void: out.ended = true)
	r.start(VN)
	for i in 200:
		if not r.running:
			break
		if r.waiting_choice:
			if step[0] == timeout_at:
				r.choose_timeout()
			else:
				r.choose(picks[mini(step[0], picks.size() - 1)])
			step[0] += 1
		else:
			r.advance()
	out.state = r.state
	r.queue_free()
	return out


func _test_runner() -> void:
	# Ajuda → ouvir (opção só aparece com ajudou) → chamar baixinho → final bom.
	var a := _play_vn([0, 2, 1])
	check(a.ended and a.ending == "good", "caminho com ajuda leva ao final bom")
	check(a.choices[1][0] == 3, "opção com condição aparece (ajudou)")
	check(a.state.aff("ana") == 2 and a.state.aff("beto") == 2, "afinidade subiu com as escolhas")
	check(a.choices[2][1] == 6.0, "escolha com tempo limite")
	# Recusa → plano sem a opção de ouvir; tempo acaba na árvore → final ruim.
	var b := _play_vn([1, 1, 1], 3)
	check(b.ending == "bad", "tempo esgotado leva ao final ruim")
	check(b.state.aff("ana") == -1, "afinidade desceu")
	check(b.state.history.size() > 5, "histórico guardou as falas")
	# Pular: vai direto até a escolha.
	var r := DialogueRunner.new()
	root.add_child(r)
	var lines := [0]
	r.line_started.connect(func(_l: DialogueLine) -> void: lines[0] += 1)
	r.start(VN)
	r.skip()
	check(r.waiting_choice and lines[0] == 1, "pular vai até a próxima escolha")
	r.queue_free()


func _test_typewriter() -> void:
	var l := TypewriterLabel.new()
	l.size = Vector2(400, 100)
	root.add_child(l)
	await process_frame
	var typed := [0]
	l.character_typed.connect(func(_c: String, _i: int) -> void: typed[0] += 1)
	l.chars_per_second = 100
	l.show_text("abcdefghij")
	check(l.visible_characters == 0 and l.is_typing(), "começa vazio")
	await wait(0.25)
	check(not l.is_typing() and typed[0] == 10, "digitou tudo (%d letras)" % typed[0])
	l.show_text("ab[wait=0.5]cd")
	await wait(0.2)
	check(l.is_typing() and l.visible_characters == 2, "pausa no meio da fala")
	l.complete()
	check(l.visible_characters == -1 and not l.is_typing(), "clique completa o texto")
	l.queue_free()


func _test_box() -> void:
	var r := DialogueRunner.new()
	r.characters.assign([load("res://data/characters/ana.tres"), load("res://data/characters/beto.tres")])
	root.add_child(r)
	var box := DialogueBox.new()
	box.runner = r
	root.add_child(box)
	await process_frame
	r.start(VN)
	await process_frame
	check(box.visible and box.label.is_typing(), "caixa abre e digita")
	box.press()
	check(not box.label.is_typing(), "primeiro clique completa")
	box.press()
	await process_frame
	check(box.line.who == "ana" and box.portrait.mood == "happy", "segundo clique avança (Ana feliz)")
	box.toggle_auto()
	box.label.complete()
	await wait(Settings.auto_delay + 1.5)
	check(box.line.who != "ana" or r.waiting_choice, "automático avança sozinho")
	box.auto_advance = false
	box.skip()
	await process_frame
	check(r.waiting_choice and box._buttons.size() == 2, "escolhas viram botões")
	box._pick(0)
	check(r.state.has("ajudou"), "botão escolhe")
	# Escolha com tempo: vai até a árvore e deixa o tempo acabar.
	for i in 30:
		if r.waiting_choice and r._choice_entry.has("timeout"):
			break
		if r.waiting_choice:
			box._pick(0)
		else:
			box.skip()
		await process_frame
	box._time_left = 0.05
	await wait(0.2)
	check(r.state.get_var("encontrada", null) == false, "tempo acabou e escolheu sozinho")
	r.queue_free()
	box.queue_free()
	await process_frame


func _test_npc() -> void:
	var path := "user://test_npc.cfg"
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	var m = load("res://demos/npc_map/npc_map.tscn").instantiate()
	m.save_path = path
	root.add_child(m)
	await process_frame
	var talk := {}
	for c in m.get_children():
		if c is Talkable:
			talk[c.start_node] = c
	var first := []
	m.runner.line_started.connect(func(l: DialogueLine) -> void: first.append(l.text))
	m._talk(talk.zilda, null)
	check(m.talking and first.size() == 1 and first[0].contains("Olá"), "conversa com Zilda")
	# Responde: pede a chave.
	for i in 20:
		if not m.runner.running:
			break
		if m.runner.waiting_choice:
			m.runner.choose(0)
		else:
			m.runner.advance()
	check(not m.talking and "chave" in m.runner.state.get_var("itens", []), "ganhou a chave (evento give_item)")
	m._cooldown = 0.0
	first.clear()
	m._talk(talk.zilda, null)
	check(first.size() == 1 and not first[0].contains("Olá"), "fala diferente na segunda vez")
	m.runner.stop()
	m._cooldown = 0.0
	m._talk(talk.tito, null)
	for i in 20:
		if not m.runner.running:
			break
		if m.runner.waiting_choice:
			m.runner.choose(0)
		else:
			m.runner.advance()
	await wait(0.1)
	check(m.runner.state.has("portao_aberto") and (m.gate.get_child(0) as CollisionShape2D).disabled, "Tito abre o portão")
	check(FileAccess.file_exists(path), "progresso salvo")
	m.queue_free()
	await process_frame
	var again = load("res://demos/npc_map/npc_map.tscn").instantiate()
	again.save_path = path
	root.add_child(again)
	await process_frame
	check(again.runner.state.has("portao_aberto") and again.runner.state.aff("zilda") == 1, "progresso carregado")
	# Debug das variáveis.
	again.debug.visible = true
	again.debug._refresh()
	check(again.debug._label.text.contains("portao_aberto"), "F1 mostra as variáveis")
	again.queue_free()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	await process_frame


func _test_quiz() -> void:
	var data := Quiz.load_json("res://data/quiz/quiz.json")
	check(data.questions.size() == 10, "10 perguntas")
	var q := Quiz.new()
	q.start(data, 42)
	var ok := true
	var moved := false
	for i in q.count():
		var cur := q.current()
		# A resposta certa continua certa depois de embaralhar.
		var original: Dictionary
		for orig: Dictionary in data.questions:
			if orig.q == cur.q:
				original = orig
		ok = ok and cur.options[cur.correct] == original.options[int(original.answer)]
		moved = moved or cur.correct != 0
		q.answer(cur.correct if i % 2 == 0 else -1)
		q.next()
	check(ok, "embaralhar mantém a resposta certa")
	check(moved, "alternativas embaralhadas")
	check(q.score == 5 and q.wrong_results().size() == 5, "pontos e erradas para revisão")
	var view := QuizView.new()
	view.quiz_path = "res://data/quiz/quiz.json"
	view.time_override = 0.3
	root.add_child(view)
	await process_frame
	await wait(0.5)
	check(view.waiting_next and view.quiz.results[0].chosen == null, "tempo por pergunta")
	for i in 9:
		view.next_question()
		view.choose(int(view.quiz.current().correct))
	view.next_question()
	check(view._end.visible and view.quiz.score == 9, "tela final com %d de 10" % view.quiz.score)
	view.queue_free()
	await process_frame


func _test_language() -> void:
	Settings.language = "en"
	Settings.apply()
	check(TranslationServer.translate("MENU_QUIT") == "Quit", "interface em inglês")
	var r := DialogueRunner.new()
	root.add_child(r)
	var text := [""]
	r.line_started.connect(func(l: DialogueLine) -> void: text[0] = l.text)
	r.start(VN)
	check(text[0].begins_with("Late afternoon"), "falas em inglês")
	r.queue_free()
	Settings.language = "pt"
	Settings.apply()
	check(TranslationServer.translate("MENU_QUIT") == "Sair", "volta para português")
	await process_frame
