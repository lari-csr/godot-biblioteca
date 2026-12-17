class_name DialogueState
extends RefCounted
## Tudo que o diálogo lembra: variáveis, afinidade, nós visitados e histórico.
## Pode ser dividido entre vários diálogos e salvo em arquivo.

signal changed

var vars: Dictionary = {}
## Afinidade por personagem: {"ana": 2, "beto": -1}.
var affinity: Dictionary = {}
## Quantas vezes cada nó foi visitado: {"arquivo:no": 1}.
var visits_count: Dictionary = {}
## Falas lidas: [{"name": ..., "color": Color, "text": ...}].
var history: Array[Dictionary] = []
var history_limit: int = 300
## Arquivo atual (para visits("no") sem dizer o arquivo).
var current_file: String = ""


func get_var(name: String, default: Variant = 0) -> Variant:
	return vars.get(name, default)


func set_var(name: String, value: Variant) -> void:
	vars[name] = value
	changed.emit()


## Aplica {"var": valor}. Texto "+1" / "-2" soma; o resto substitui.
func apply_set(d: Dictionary) -> void:
	for k: String in d:
		var v: Variant = d[k]
		if v is String and v.length() > 1 and (v[0] == "+" or v[0] == "-") and v.substr(1).is_valid_float():
			var cur: Variant = vars.get(k, 0)
			var base := float(cur) if (cur is int or cur is float) else 0.0
			var res: float = base + (v as String).to_float()
			vars[k] = int(res) if is_equal_approx(res, roundf(res)) else res
		else:
			vars[k] = v
	changed.emit()


func add_affinity(who: String, amount: int) -> void:
	affinity[who] = int(affinity.get(who, 0)) + amount
	changed.emit()


func add_history(name: String, color: Color, text: String) -> void:
	history.append({"name": name, "color": color, "text": text})
	while history.size() > history_limit:
		history.pop_front()


func visit(key: String) -> void:
	visits_count[key] = int(visits_count.get(key, 0)) + 1
	changed.emit()


# --- Funções que as condições podem usar ---

## affinity("ana") >= 2
func aff(who: String) -> int:
	return int(affinity.get(who, 0))


## visits("inicio") > 0  (nó do arquivo atual, ou "arquivo:no").
func visits(node: String) -> int:
	var key := node if ":" in node else current_file + ":" + node
	return int(visits_count.get(key, 0))


## has("chave") — a variável existe e não é falsa/zero.
func has(name: String) -> bool:
	var v: Variant = vars.get(name, null)
	if v == null:
		return false
	if v is bool:
		return v
	if v is int or v is float:
		return v != 0
	if v is String:
		return v != ""
	return true


## Confere uma condição, ex.: "coragem >= 2 and not viu_bilhete".
## Variáveis que não existem valem 0.
func check(condition: String) -> bool:
	condition = condition.strip_edges()
	if condition == "":
		return true
	# "affinity" já é o nome do dicionário: por baixo, chama aff().
	var expr_text := condition.replace("affinity(", "aff(")
	var names := _identifiers(expr_text)
	var values := []
	for n in names:
		values.append(vars.get(n, 0))
	var e := Expression.new()
	if e.parse(expr_text, PackedStringArray(names)) != OK:
		push_warning("Condição inválida: %s (%s)" % [condition, e.get_error_text()])
		return false
	var r: Variant = e.execute(values, self, false)
	if e.has_execute_failed():
		push_warning("Condição falhou: " + condition)
		return false
	return bool(r)


func reset() -> void:
	vars.clear()
	affinity.clear()
	visits_count.clear()
	history.clear()
	changed.emit()


func save(path: String) -> Error:
	var cfg := ConfigFile.new()
	cfg.set_value("state", "vars", vars)
	cfg.set_value("state", "affinity", affinity)
	cfg.set_value("state", "visits", visits_count)
	return cfg.save(path)


func load_file(path: String) -> bool:
	var cfg := ConfigFile.new()
	if cfg.load(path) != OK:
		return false
	vars = cfg.get_value("state", "vars", {})
	affinity = cfg.get_value("state", "affinity", {})
	visits_count = cfg.get_value("state", "visits", {})
	changed.emit()
	return true


## Nomes de variáveis usados na condição (sem palavras-chave, funções e textos).
func _identifiers(text: String) -> Array[String]:
	var no_strings := RegEx.create_from_string("\"[^\"]*\"|'[^']*'").sub(text, "", true)
	var re := RegEx.create_from_string("[A-Za-z_][A-Za-z0-9_]*(\\s*\\()?")
	var out: Array[String] = []
	for m in re.search_all(no_strings):
		var word := m.get_string().strip_edges()
		if word.ends_with("("):
			continue
		if word in ["and", "or", "not", "true", "false", "null", "in"] or word in out:
			continue
		out.append(word)
	return out
