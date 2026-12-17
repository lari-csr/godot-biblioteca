class_name DialogueRunner
extends Node
## Lê o diálogo do JSON e anda por ele. Não desenha nada: avisa por sinais
## e espera advance() (depois de uma fala) ou choose(i) (depois de escolhas).
## Formato do JSON: veja dialogue/COMO_FUNCIONA.md.

signal started
signal line_started(line: DialogueLine)
## options: [{"text": "...", "index": i}]. timeout: 0 = sem tempo.
signal choices_started(options: Array[Dictionary], timeout: float)
## Evento do diálogo, ex.: give_item ["chave"], play_sound ["door"], change_scene [...].
signal event_triggered(event_name: String, args: Array)
signal ended

## Personagens que podem aparecer em "who".
@export var characters: Array[CharacterData] = []

var state: DialogueState = DialogueState.new()
var data: Dictionary = {}
var file_id: String = ""
var running: bool = false
var waiting_choice: bool = false

var _node: String = ""
var _index: int = 0
var _options: Array[Dictionary] = []
var _choice_entry: Dictionary = {}


## Lê um arquivo JSON. Devolve {} se der erro.
static func load_json(path: String) -> Dictionary:
	var f := FileAccess.open(path, FileAccess.READ)
	if not f:
		push_error("Diálogo não encontrado: " + path)
		return {}
	var json := JSON.new()
	if json.parse(f.get_as_text()) != OK:
		push_error("JSON inválido em %s, linha %d: %s" % [path, json.get_error_line(), json.get_error_message()])
		return {}
	return json.data if json.data is Dictionary else {}


## Começa. source: caminho do .json ou um Dictionary já lido. node vazio: "start" do arquivo.
func start(source: Variant, node: String = "") -> void:
	if source is String:
		file_id = (source as String).get_file().get_basename()
		data = load_json(source)
	else:
		data = source
		file_id = data.get("id", "dialogo")
	if data.is_empty():
		return
	state.current_file = file_id
	running = true
	started.emit()
	_goto(node if node != "" else str(data.get("start", "start")))
	_run()


func character(id: String) -> CharacterData:
	for c in characters:
		if c and String(c.id) == id:
			return c
	return null


## Continua depois de uma fala.
func advance() -> void:
	if not running or waiting_choice:
		return
	var entry := _entry()
	_index += 1
	if _after(entry):
		_run()


## Escolhe a opção i (índice de options mostradas).
func choose(i: int) -> void:
	if not waiting_choice or i < 0 or i >= _options.size():
		return
	waiting_choice = false
	var opt: Dictionary = _options[i].entry
	state.add_history("", Color(0.6, 0.8, 1), "> " + Settings.pick(opt.get("text", "")))
	_apply(opt)
	_index += 1
	if _after(opt):
		_run()


## O tempo da escolha acabou: vai para timeout_goto ou escolhe timeout_option.
func choose_timeout() -> void:
	if not waiting_choice:
		return
	if _choice_entry.has("timeout_goto"):
		waiting_choice = false
		state.add_history("", Color(0.6, 0.8, 1), "> ...")
		_goto(str(_choice_entry.timeout_goto))
		_run()
	else:
		choose(clampi(int(_choice_entry.get("timeout_option", _options.size() - 1)), 0, _options.size() - 1))


## Pula as falas até a próxima escolha ou o fim (as variáveis e eventos ainda acontecem).
func skip() -> void:
	if not running or waiting_choice:
		return
	_skipping = true
	advance()
	_skipping = false


func stop() -> void:
	if running:
		running = false
		waiting_choice = false
		ended.emit()


var _skipping: bool = false


func _goto(node: String) -> void:
	_node = node
	_index = 0
	state.visit(file_id + ":" + node)


func _entry() -> Dictionary:
	var nodes: Dictionary = data.get("nodes", {})
	var list: Array = nodes.get(_node, [])
	return list[_index] if _index < list.size() else {}


func _run() -> void:
	while running:
		var nodes: Dictionary = data.get("nodes", {})
		if not nodes.has(_node):
			push_error("Nó não existe: " + _node)
			stop()
			return
		var list: Array = nodes[_node]
		if _index >= list.size():
			# Fim do nó: segue para "next" do arquivo? Não: termina.
			stop()
			return
		var entry: Dictionary = list[_index]
		if entry.has("if") and not state.check(str(entry["if"])):
			_index += 1
			continue
		_apply(entry)
		if entry.has("choice"):
			_show_choices(entry)
			return
		if entry.has("text"):
			var line := _make_line(entry)
			state.add_history(line.display_name, line.name_color, TextParser.parse(line.text).bbcode)
			if _skipping:
				_index += 1
				if not _after(entry):
					return
				continue
			line_started.emit(line)
			return
		_index += 1
		if not _after(entry):
			return


## goto / end depois de uma entrada. Devolve false se terminou.
func _after(entry: Dictionary) -> bool:
	if entry.get("end", false):
		stop()
		return false
	if entry.has("goto"):
		_goto(str(entry["goto"]))
	return running


## set, affinity e event de uma entrada (ou de uma opção).
func _apply(entry: Dictionary) -> void:
	if entry.has("set"):
		state.apply_set(entry["set"])
	if entry.has("affinity"):
		var aff: Dictionary = entry["affinity"]
		for who: String in aff:
			state.add_affinity(who, int(aff[who]))
	if entry.has("event"):
		var args: Array = entry.get("args", [])
		event_triggered.emit(str(entry["event"]), args)


func _make_line(entry: Dictionary) -> DialogueLine:
	var line := DialogueLine.new()
	line.who = str(entry.get("who", ""))
	line.character = character(line.who)
	line.display_name = line.character.display_name if line.character else (Settings.pick(entry.get("name", "")) if entry.has("name") else "")
	line.name_color = line.character.name_color if line.character else Color(0.85, 0.85, 0.85)
	line.mood = CharacterData.mood_id(str(entry.get("mood", "normal")))
	line.text = TextParser.fill_vars(Settings.pick(entry["text"]), state.vars)
	line.entry = entry
	return line


func _show_choices(entry: Dictionary) -> void:
	_options.clear()
	_choice_entry = entry
	var shown: Array[Dictionary] = []
	for opt: Dictionary in entry["choice"]:
		if opt.has("if") and not state.check(str(opt["if"])):
			continue
		_options.append({"entry": opt})
		shown.append({"text": TextParser.fill_vars(Settings.pick(opt.get("text", "")), state.vars), "index": shown.size()})
	if shown.is_empty():
		_index += 1
		_run()
		return
	waiting_choice = true
	choices_started.emit(shown, float(entry.get("timeout", 0.0)))
