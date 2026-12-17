class_name Quiz
extends RefCounted
## Lógica do quiz (sem visual): lê o JSON, embaralha alternativas, confere
## respostas, conta pontos e guarda o que foi errado para a revisão.

## O JSON lido: {"title", "time_per_question", "questions": [{"q", "options", "answer", "explain"}]}.
var data: Dictionary = {}
## Perguntas da partida. Cada uma: {"q", "options" (embaralhadas), "correct" (índice), "explain"}.
var questions: Array[Dictionary] = []
var index: int = 0
var score: int = 0
## Uma entrada por pergunta respondida: {"q", "chosen", "correct", "explain", "right"}.
var results: Array[Dictionary] = []
var rng := RandomNumberGenerator.new()


static func load_json(path: String) -> Dictionary:
	var f := FileAccess.open(path, FileAccess.READ)
	if not f:
		push_error("Quiz não encontrado: " + path)
		return {}
	var json := JSON.new()
	if json.parse(f.get_as_text()) != OK:
		push_error("JSON inválido em %s, linha %d: %s" % [path, json.get_error_line(), json.get_error_message()])
		return {}
	return json.data


## Começa. seed_value 0 = ordem diferente a cada partida.
func start(source: Variant, seed_value: int = 0) -> void:
	data = load_json(source) if source is String else source
	if seed_value != 0:
		rng.seed = seed_value
	else:
		rng.randomize()
	questions.clear()
	results.clear()
	index = 0
	score = 0
	var list: Array = data.get("questions", [])
	for q: Dictionary in list:
		var opts: Array = q.get("options", [])
		var order := range(opts.size())
		_shuffle(order)
		var shuffled: Array = []
		for i in order:
			shuffled.append(opts[i])
		questions.append({"q": q.get("q", ""), "options": shuffled, "correct": order.find(int(q.get("answer", 0))), "explain": q.get("explain", "")})
	if data.get("shuffle_questions", false):
		_shuffle(questions)


func count() -> int:
	return questions.size()


func current() -> Dictionary:
	return questions[index] if index < questions.size() else {}


func is_finished() -> bool:
	return index >= questions.size()


func time_limit() -> float:
	return float(data.get("time_per_question", 0.0))


## Responde a pergunta atual. choice -1 = acabou o tempo. Devolve se acertou.
func answer(choice: int) -> bool:
	var q := current()
	var right := choice == int(q.correct)
	if right:
		score += 1
	results.append({"q": q.q, "chosen": q.options[choice] if choice >= 0 else null,
		"correct": q.options[int(q.correct)], "explain": q.explain, "right": right})
	return right


func next() -> void:
	index += 1


func wrong_results() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for r in results:
		if not r.right:
			out.append(r)
	return out


func _shuffle(arr: Array) -> void:
	for i in range(arr.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var t: Variant = arr[i]
		arr[i] = arr[j]
		arr[j] = t
