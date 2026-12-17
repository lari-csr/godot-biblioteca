extends SceneTree
## Gera cartas, fases em Resource, fichas (info.tres), cenas dos puzzles
## e a lista do menu. Rode: godot --headless --path . -s res://tools/make_resources.gd


func _init() -> void:
	var cards := _make_cards()
	_make_memory_levels(cards)
	_make_sequence_levels()
	# A lista do menu fica em menu/main_menu.tscn (variável puzzles).
	for p in PUZZLES:
		_make_puzzle(p)
	print("Recursos gerados.")
	quit()


const PUZZLES := [
	{"id": "memory", "title": "Memória", "color": Color(0.95, 0.45, 0.55),
		"desc": "Vire duas cartas por vez e ache os pares."},
	{"id": "sequence", "title": "Sequência", "color": Color(0.95, 0.75, 0.25),
		"desc": "Repita a sequência de cores e sons. Ela cresce e acelera."},
	{"id": "lights", "title": "Luzes", "color": Color(1.0, 0.9, 0.4),
		"desc": "Clicar inverte a peça e as vizinhas. Apague todas."},
	{"id": "sokoban", "title": "Caixas", "color": Color(0.8, 0.55, 0.3),
		"desc": "Empurre as caixas até os alvos. Não dá para puxar!"},
	{"id": "sliding", "title": "Deslizar", "color": Color(0.45, 0.75, 0.95),
		"desc": "Deslize as peças até ordenar a imagem ou os números."},
	{"id": "pipes", "title": "Canos", "color": Color(0.35, 0.85, 0.7),
		"desc": "Gire as peças até a água chegar em todos os canos."},
	{"id": "match3", "title": "Combinar 3", "color": Color(0.7, 0.5, 0.95),
		"desc": "Troque peças vizinhas para formar linhas de 3 ou mais."},
	{"id": "jigsaw", "title": "Encaixe", "color": Color(0.55, 0.85, 0.4),
		"desc": "Arraste as peças até o lugar certo. Elas encaixam sozinhas."},
]


func _make_cards() -> Array[CardData]:
	DirAccess.make_dir_recursive_absolute("res://memory/cards")
	# nome, cor, lados, anel, rotação
	var defs := [
		["circulo", Color(0.95, 0.35, 0.35), 0, false, 0.0],
		["triangulo", Color(0.35, 0.8, 0.4), 3, false, -90.0],
		["quadrado", Color(0.35, 0.55, 0.95), 4, false, 45.0],
		["losango", Color(0.95, 0.8, 0.25), 4, false, 0.0],
		["pentagono", Color(0.75, 0.4, 0.9), 5, false, -90.0],
		["hexagono", Color(0.3, 0.85, 0.85), 6, false, 0.0],
		["anel", Color(0.95, 0.55, 0.2), 0, true, 0.0],
		["triangulo_inv", Color(0.95, 0.45, 0.75), 3, false, 90.0],
		["moldura", Color(0.6, 0.9, 0.3), 4, true, 45.0],
		["octogono", Color(0.9, 0.9, 0.9), 8, false, 22.5],
		["hex_anel", Color(0.45, 0.45, 0.95), 6, true, 0.0],
		["pent_anel", Color(0.95, 0.3, 0.5), 5, true, -90.0],
	]
	var out: Array[CardData] = []
	for d in defs:
		var c := CardData.new()
		c.display_name = d[0]
		c.color = d[1]
		c.sides = d[2]
		c.ring = d[3]
		c.rotation_degrees = d[4]
		var path := "res://memory/cards/%s.tres" % d[0]
		ResourceSaver.save(c, path)
		out.append(load(path))
	return out


func _make_memory_levels(cards: Array[CardData]) -> void:
	DirAccess.make_dir_recursive_absolute("res://memory/levels")
	# título, colunas, linhas, 3★, 2★, espiar
	var defs := [
		["Três pares", 3, 2, 4, 6, 1.0],
		["Seis pares", 4, 3, 10, 14, 0.8],
		["Oito pares", 4, 4, 14, 20, 0.0],
		["Doze pares", 6, 4, 22, 30, 0.0],
	]
	for i in defs.size():
		var d: Array = defs[i]
		var l := MemoryLevel.new()
		l.title = d[0]
		l.columns = d[1]
		l.rows = d[2]
		l.three_star_moves = d[3]
		l.two_star_moves = d[4]
		l.peek_time = d[5]
		l.hint_text = "Lembre onde cada carta apareceu."
		for k in l.columns * l.rows / 2:
			l.cards.append(cards[k])
		ResourceSaver.save(l, "res://memory/levels/%d.tres" % (i + 1))


func _make_sequence_levels() -> void:
	DirAccess.make_dir_recursive_absolute("res://sequence/levels")
	var all_colors := [Color(0.9, 0.25, 0.25), Color(0.25, 0.75, 0.3), Color(0.25, 0.45, 0.95),
		Color(0.95, 0.8, 0.2), Color(0.75, 0.35, 0.9), Color(0.25, 0.85, 0.85),
		Color(0.95, 0.55, 0.2), Color(0.9, 0.9, 0.9)]
	# Escala maior: dó ré mi fá sol lá si dó.
	var all_notes := [262.0, 294.0, 330.0, 349.0, 392.0, 440.0, 494.0, 523.0]
	# título, botões, colunas, rodadas, intervalo, aceleração
	var defs := [
		["Quatro cores", 4, 2, 6, 0.6, 0.04],
		["Seis cores", 6, 3, 8, 0.5, 0.035],
		["Oito cores", 8, 4, 12, 0.45, 0.03],
	]
	for i in defs.size():
		var d: Array = defs[i]
		var l := SequenceLevel.new()
		l.title = d[0]
		l.colors = PackedColorArray(all_colors.slice(0, d[1]))
		l.notes = PackedFloat32Array(all_notes.slice(0, d[1]))
		l.columns = d[2]
		l.rounds = d[3]
		l.start_interval = d[4]
		l.speed_up = d[5]
		l.hint_text = "Diga as cores em voz baixa enquanto vê."
		ResourceSaver.save(l, "res://sequence/levels/%d.tres" % (i + 1))


func _make_puzzle(p: Dictionary) -> PuzzleInfo:
	var id: String = p.id
	# Cena mínima: um Node2D com o script do puzzle.
	var root := Node2D.new()
	root.name = id.capitalize().replace(" ", "")
	root.set_script(load("res://%s/%s.gd" % [id, id]))
	var packed := PackedScene.new()
	packed.pack(root)
	var scene_path := "res://%s/%s.tscn" % [id, id]
	ResourceSaver.save(packed, scene_path)
	root.free()

	var info := PuzzleInfo.new()
	info.id = id
	info.title = p.title
	info.description = p.desc
	info.color = p.color
	info.scene = load(scene_path)
	if FileAccess.file_exists("res://%s/levels.txt" % id):
		info.levels_file = "res://%s/levels.txt" % id
	else:
		var dir := "res://%s/levels" % id
		var files := Array(DirAccess.get_files_at(dir))
		files.sort()
		for f: String in files:
			if f.ends_with(".tres"):
				info.levels.append(load(dir + "/" + f))
	var path := "res://%s/info.tres" % id
	ResourceSaver.save(info, path)
	return load(path)

