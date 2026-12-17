class_name TextParser
extends RefCounted
## Prepara o texto de uma fala para o RichTextLabel:
## - tira as pausas [wait=0.5] (ou [pausa=0.5]) e guarda onde elas ficam;
## - troca {variavel} pelo valor;
## - deixa o resto do BBCode ([color], [shake], [wave]...) como está.

## Resultado: "bbcode" (texto pronto) e "pauses" ({posição da letra: segundos}).
static func parse(raw: String, vars: Dictionary = {}) -> Dictionary:
	var text := fill_vars(raw, vars)
	var out := ""
	var pauses := {}
	var count := 0
	var i := 0
	while i < text.length():
		var ch := text[i]
		if ch == "[":
			var close := text.find("]", i)
			if close < 0:
				out += ch
				count += 1
				i += 1
				continue
			var tag := text.substr(i + 1, close - i - 1)
			var secs := _pause_seconds(tag)
			if secs >= 0.0:
				pauses[count] = pauses.get(count, 0.0) + secs
			else:
				out += "[" + tag + "]"
			i = close + 1
			continue
		out += ch
		count += 1
		i += 1
	return {"bbcode": out, "pauses": pauses}


## Troca {nome} pelo valor da variável (some se não existe).
static func fill_vars(text: String, vars: Dictionary) -> String:
	if not "{" in text:
		return text
	var re := RegEx.create_from_string("\\{(\\w+)\\}")
	var out := text
	for m in re.search_all(text):
		var key := m.get_string(1)
		out = out.replace(m.get_string(), str(vars.get(key, "")))
	return out


## Texto sem nenhuma tag (para o histórico em texto simples, se precisar).
static func strip_tags(text: String) -> String:
	var re := RegEx.create_from_string("\\[[^\\]]*\\]")
	return re.sub(text, "", true)


static func _pause_seconds(tag: String) -> float:
	for prefix in ["wait=", "pausa=", "p="]:
		if tag.begins_with(prefix):
			return maxf(0.0, tag.substr(prefix.length()).to_float())
	return -1.0
