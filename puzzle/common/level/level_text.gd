class_name LevelText
extends RefCounted
## Lê fases de um arquivo de texto. Formato:
##
##   ; comentário
##   = Nome da fase          <- começa uma fase nova
##   stars: 10 14            <- movimentos para 3 e 2 estrelas
##   time: 30 60             <- segundos para 3 e 2 estrelas
##   hint: texto da dica
##   chave: valor            <- qualquer outra opção (vai para options)
##   #####                   <- o resto é o desenho, linha por linha
##   #@$.#
##   #####
##
## As opções são "palavra: valor" com a palavra em minúsculas no começo da linha.


static func load_file(path: String) -> Array[PuzzleLevel]:
	var f := FileAccess.open(path, FileAccess.READ)
	if not f:
		push_error("Não abriu as fases: " + path)
		return []
	return parse(f.get_as_text())


static func parse(text: String) -> Array[PuzzleLevel]:
	var levels: Array[PuzzleLevel] = []
	var current: PuzzleLevel = null
	var option := RegEx.create_from_string("^([a-z_]+):\\s*(.*)$")
	for raw in text.split("\n"):
		var line := raw.trim_suffix("\r")
		if line.begins_with(";"):
			continue
		if line.begins_with("="):
			current = PuzzleLevel.new()
			current.title = line.substr(1).strip_edges()
			levels.append(current)
			continue
		if not current:
			continue
		var m := option.search(line)
		if m:
			_set_option(current, m.get_string(1), m.get_string(2).strip_edges())
		elif line.strip_edges() != "":
			current.map.append(line)
	return levels


static func _set_option(level: PuzzleLevel, key: String, value: String) -> void:
	var nums := value.split(" ", false)
	match key:
		"stars":
			level.three_star_moves = int(nums[0])
			level.two_star_moves = int(nums[1]) if nums.size() > 1 else int(nums[0]) * 2
		"time":
			level.three_star_time = float(nums[0])
			level.two_star_time = float(nums[1]) if nums.size() > 1 else float(nums[0]) * 2.0
		"hint":
			level.hint_text = value
		_:
			level.options[key] = value
