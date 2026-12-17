extends SceneTree
## Gera as cenas e recursos das duas demos.
## Rodar: godot --headless --path . -s res://tools/build_demos.gd
## Depois disso, dá para editar tudo no editor normalmente
## (mas rodar de novo sobrescreve as mudanças).

const ESC := "res://demos/escape_room/"
const HID := "res://demos/hidden_objects/"
const MENU := "res://menu/main_menu.tscn"

const WALL := Color(0.22, 0.3, 0.32)
const FLOOR := Color(0.42, 0.3, 0.2)


func _initialize() -> void:
	for d in [ESC + "items", ESC + "rooms", ESC + "closeups", HID + "items"]:
		DirAccess.make_dir_recursive_absolute(d)
	_build_escape_room()
	_build_hidden_objects()
	print("demos geradas")
	quit()


# --- Ajudantes ---

func _act(props: Dictionary) -> ActionData:
	var a := ActionData.new()
	for k in props:
		a.set(k, props[k])
	return a


func _obj(name: String, desc: String, verb: ObjectData.Verb, look: Array = [], interact: Array = [], uses: Array = [], walk := true) -> ObjectData:
	var o := ObjectData.new()
	o.display_name = name
	o.description = desc
	o.verb = verb
	o.on_look.assign(look)
	o.on_interact.assign(interact)
	o.item_uses.assign(uses)
	o.walk_to = walk
	return o


func _use(item: ItemData, action: ActionData) -> ItemUseData:
	var u := ItemUseData.new()
	u.item = item
	u.action = action
	return u


func _hotspot(parent: Node, name: String, pts: PackedVector2Array, data: ObjectData, hide_if := "", show_if := "") -> Hotspot:
	var h := Hotspot.new()
	h.name = name
	h.polygon = pts
	h.data = data
	h.hide_if = hide_if
	h.show_if = show_if
	parent.add_child(h)
	return h


func _poly(parent: Node, pts: PackedVector2Array, color: Color, name := "") -> Polygon2D:
	var p := Polygon2D.new()
	p.polygon = pts
	p.color = color
	if name != "":
		p.name = name
	parent.add_child(p)
	return p


func _rect(x: float, y: float, w: float, h: float) -> PackedVector2Array:
	return PackedVector2Array([Vector2(x, y), Vector2(x + w, y), Vector2(x + w, y + h), Vector2(x, y + h)])


func _circle(c: Vector2, r: float, n := 16, ry := -1.0) -> PackedVector2Array:
	var out := PackedVector2Array()
	for i in n:
		var a := TAU * i / n
		out.append(c + Vector2(cos(a) * r, sin(a) * (r if ry < 0.0 else ry)))
	return out


func _item(dir: String, id: String, name: String, desc: String, polys: Array, colors: Array, look: ActionData = null) -> ItemData:
	var it := ItemData.new()
	it.id = StringName(id)
	it.display_name = name
	it.description = desc
	it.on_look = look
	var typed: Array[PackedVector2Array] = []
	for p in polys:
		typed.append(p)
	it.icon_polygons = typed
	it.icon_colors = PackedColorArray(colors)
	var path := dir + "items/" + id + ".tres"
	ResourceSaver.save(it, path)
	# Carrega do arquivo para as cenas guardarem o caminho (e não uma cópia).
	return ResourceLoader.load(path, "", ResourceLoader.CACHE_MODE_REPLACE) as ItemData


func _save(root: Node, path: String) -> void:
	_own(root, root)
	var ps := PackedScene.new()
	ps.pack(root)
	var err := ResourceSaver.save(ps, path)
	if err != OK:
		push_error("erro ao salvar " + path)
	root.free()


func _own(n: Node, root: Node) -> void:
	for c in n.get_children():
		c.owner = root
		_own(c, root)


## Sala com parede, chão, área de andar e entradas.
func _room(name: String, wall: Color, floor_color: Color, obstacles: Array, entries: Dictionary) -> Room:
	var r := Room.new()
	r.name = name.replace(" ", "")
	r.room_name = name
	r.far_y = 215.0
	r.near_y = 305.0
	r.far_scale = 0.72
	r.near_scale = 1.0
	var bg := Node2D.new()
	bg.name = "Fundo"
	r.add_child(bg)
	_poly(bg, _rect(0, 0, 640, 212), wall, "Parede")
	_poly(bg, _rect(0, 205, 640, 107), floor_color, "Chao")
	_poly(bg, _rect(0, 203, 640, 4), wall.darkened(0.4), "Rodape")
	var wa := WalkArea.new()
	wa.name = "WalkArea"
	wa.polygon = PackedVector2Array([Vector2(14, 214), Vector2(626, 214), Vector2(636, 308), Vector2(4, 308)])
	r.add_child(wa)
	for i in obstacles.size():
		var o := WalkObstacle.new()
		o.name = "Obstaculo%d" % (i + 1)
		o.polygon = obstacles[i]
		wa.add_child(o)
	r.walk_area = wa
	var en := Node2D.new()
	en.name = "Entries"
	r.add_child(en)
	for k in entries:
		var m := Marker2D.new()
		m.name = k
		m.position = entries[k]
		en.add_child(m)
	return r


## Seta de saída na borda (esquerda ou direita).
func _exit_arrow(parent: Node, name: String, left: bool, room_path: String, entry: String) -> void:
	var x := 6.0 if left else 600.0
	var pts := PackedVector2Array([Vector2(x, 228), Vector2(x + 34, 228), Vector2(x + 34, 272), Vector2(x, 272)])
	var h := _hotspot(parent, "Saida" + name, pts,
		_obj(name, "Passagem para: " + name + ".", ObjectData.Verb.EXIT, [], [_act({go_to_room = room_path, entry = entry})]))
	h.walk_point = Vector2(x + 17 + (14 if left else -14), 262)
	# Desenho da seta.
	var c := Vector2(x + 17, 250)
	var d := -1.0 if left else 1.0
	_poly(h, PackedVector2Array([c + Vector2(-10 * d, -6), c + Vector2(2 * d, -6), c + Vector2(2 * d, -13),
		c + Vector2(14 * d, 0), c + Vector2(2 * d, 13), c + Vector2(2 * d, 6), c + Vector2(-10 * d, 6)]), Color(1, 0.9, 0.5, 0.8))


## Close: fundo grande no meio da tela.
func _closeup(name: String, bg_color: Color) -> Room:
	var r := Room.new()
	r.name = name.replace(" ", "")
	r.room_name = name
	r.closeup = true
	_poly(r, _rect(120, 30, 400, 240), bg_color.darkened(0.5), "Moldura")
	_poly(r, _rect(126, 36, 388, 228), bg_color, "Fundo")
	return r


# --- Sala de fuga ---

func _build_escape_room() -> void:
	var gold := Color(0.95, 0.78, 0.25)
	var paper := Color(0.95, 0.92, 0.8)
	var ink := Color(0.3, 0.3, 0.4)

	# Itens.
	var chave := _item(ESC, "chave", "Chave pequena", "Uma chave pequena e dourada.", [
		_circle(Vector2(-0.55, 0), 0.38, 10),
		_rect(-0.25, -0.1, 1.1, 0.2),
		_rect(0.5, 0.1, 0.12, 0.25), _rect(0.7, 0.1, 0.12, 0.35)], [gold])
	var lanterna := _item(ESC, "lanterna", "Lanterna", "Uma lanterna. Está sem pilha.", [
		_rect(-0.9, -0.22, 1.1, 0.44),
		PackedVector2Array([Vector2(0.2, -0.22), Vector2(0.6, -0.45), Vector2(0.6, 0.45), Vector2(0.2, 0.22)])],
		[Color(0.45, 0.45, 0.5), Color(0.7, 0.7, 0.75)])
	var pilhas := _item(ESC, "pilhas", "Pilhas", "Duas pilhas novas.", [
		_rect(-0.7, -0.35, 0.55, 0.9), _rect(-0.55, -0.48, 0.25, 0.13),
		_rect(0.15, -0.35, 0.55, 0.9), _rect(0.3, -0.48, 0.25, 0.13)],
		[Color(0.2, 0.6, 0.3), Color(0.8, 0.8, 0.8), Color(0.2, 0.6, 0.3), Color(0.8, 0.8, 0.8)])
	var acesa := _item(ESC, "lanterna_acesa", "Lanterna acesa", "A lanterna funciona!", [
		PackedVector2Array([Vector2(0.55, -0.3), Vector2(1.0, -0.8), Vector2(1.0, 0.8), Vector2(0.55, 0.3)]),
		_rect(-0.95, -0.2, 1.0, 0.4),
		PackedVector2Array([Vector2(0.05, -0.2), Vector2(0.5, -0.4), Vector2(0.5, 0.4), Vector2(0.05, 0.2)])],
		[Color(1, 0.95, 0.5, 0.8), Color(0.45, 0.45, 0.5), Color(0.7, 0.7, 0.75)])
	var meia_a := _item(ESC, "bilhete_a", "Metade de bilhete", "Um bilhete rasgado: \"A senha é a hora...\"", [
		PackedVector2Array([Vector2(-0.8, -0.6), Vector2(0.1, -0.6), Vector2(0.0, -0.3), Vector2(0.15, 0.0), Vector2(-0.05, 0.3), Vector2(0.1, 0.6), Vector2(-0.8, 0.6)]),
		_rect(-0.65, -0.35, 0.55, 0.08), _rect(-0.65, -0.05, 0.6, 0.08), _rect(-0.65, 0.25, 0.5, 0.08)],
		[paper, ink])
	var meia_b := _item(ESC, "bilhete_b", "Outra metade", "A outra metade: \"...em que o relógio parou.\"", [
		PackedVector2Array([Vector2(-0.1, -0.6), Vector2(0.8, -0.6), Vector2(0.8, 0.6), Vector2(-0.1, 0.6), Vector2(0.05, 0.3), Vector2(-0.15, 0.0), Vector2(0.0, -0.3)]),
		_rect(0.1, -0.35, 0.55, 0.08), _rect(0.1, -0.05, 0.6, 0.08), _rect(0.1, 0.25, 0.4, 0.08)],
		[paper, ink])
	var bilhete := _item(ESC, "bilhete", "Bilhete", "O bilhete inteiro.", [
		_rect(-0.8, -0.6, 1.6, 1.2),
		_rect(-0.6, -0.35, 1.2, 0.08), _rect(-0.6, -0.05, 1.1, 0.08), _rect(-0.6, 0.25, 0.9, 0.08)],
		[paper, ink],
		_act({text = "\"A senha é a hora em que o relógio parou.\"", journal = "Bilhete: a senha é a hora em que o relógio parou."}))

	var rooms := ESC + "rooms/"
	var cl := ESC + "closeups/"

	# Escritório (início).
	var esc := _room("Escritório", WALL, FLOOR, [_rect(84, 214, 156, 30)],
		{"inicio": Vector2(330, 280), "esquerda": Vector2(60, 272), "direita": Vector2(580, 272)})
	var bg := esc.get_node("Fundo")
	# Mesa.
	_poly(bg, _rect(80, 172, 164, 10), Color(0.5, 0.32, 0.18), "Tampo")
	_poly(bg, _rect(88, 182, 148, 58), Color(0.4, 0.25, 0.14), "Mesa")
	_poly(bg, _rect(108, 150, 26, 22), Color(0.85, 0.85, 0.75), "Papel")
	# Pôster.
	var poster := _hotspot(esc, "Poster", _rect(420, 50, 64, 80),
		_obj("Pôster", "Um pôster de um farol à noite. Bonito, mas não ajuda.", ObjectData.Verb.LOOK))
	_poly(poster, _rect(420, 50, 64, 80), Color(0.12, 0.15, 0.3))
	_poly(poster, _rect(448, 80, 8, 40), Color(0.9, 0.9, 0.9))
	_poly(poster, PackedVector2Array([Vector2(452, 82), Vector2(484, 70), Vector2(484, 94)]), Color(1, 0.95, 0.5, 0.6))
	# Porta de saída com cadeado.
	var porta := _hotspot(esc, "Porta", _rect(282, 92, 76, 116),
		_obj("Porta de saída", "", ObjectData.Verb.USE,
			[_act({if_flags = PackedStringArray(["porta_destrancada"]), text = "A porta está destrancada!"}),
			_act({text = "A porta de saída. Um cadeado de 4 números trava a maçaneta."})],
			[_act({if_flags = PackedStringArray(["porta_destrancada"]), ending = "Você abriu a porta e escapou!\n\nFim da demo."}),
			_act({closeup = cl + "cadeado.tscn"})]))
	porta.walk_point = Vector2(320, 228)
	_poly(porta, _rect(278, 88, 84, 122), Color(0.25, 0.15, 0.08))
	_poly(porta, _rect(282, 92, 76, 116), Color(0.55, 0.35, 0.2))
	_poly(porta, _circle(Vector2(346, 152), 4, 8), gold)
	var trava := FlagToggle.new()
	trava.name = "Cadeado"
	trava.flag = "porta_destrancada"
	trava.show_when_set = false
	porta.add_child(trava)
	_poly(trava, _rect(338, 158, 16, 14), gold.darkened(0.2))
	var luz := FlagToggle.new()
	luz.name = "LuzVerde"
	luz.flag = "porta_destrancada"
	porta.add_child(luz)
	_poly(luz, _circle(Vector2(320, 80), 5, 10), Color(0.3, 1, 0.4))
	# Gaveta da mesa.
	var gaveta := _hotspot(esc, "Gaveta", _rect(150, 196, 70, 22),
		_obj("Gaveta", "", ObjectData.Verb.USE,
			[_act({if_flags = PackedStringArray(["gaveta_aberta"]), text = "A gaveta que abri com a chave."}),
			_act({text = "Uma gaveta com fechadura pequena."})],
			[_act({if_flags = PackedStringArray(["gaveta_aberta"]), closeup = cl + "gaveta.tscn"}),
			_act({text = "Está trancada. Precisa de uma chave."})],
			[_use(chave, _act({text = "A chave serviu! A gaveta abriu.", consume_item = true,
				set_flags = PackedStringArray(["gaveta_aberta"]), closeup = cl + "gaveta.tscn"}))]))
	gaveta.walk_point = Vector2(185, 256)
	_poly(gaveta, _rect(150, 196, 70, 22), Color(0.5, 0.32, 0.18))
	_poly(gaveta, _rect(180, 205, 10, 4), gold)
	# Gato que dá dicas (fala).
	var gato := _hotspot(esc, "Gato", PackedVector2Array([Vector2(470, 270), Vector2(474, 240), Vector2(468, 222),
		Vector2(476, 228), Vector2(486, 228), Vector2(494, 222), Vector2(490, 240), Vector2(500, 270)]),
		_obj("Gato", "Um gato cinza. Parece saber de tudo.", ObjectData.Verb.TALK, [], [
			_act({if_flags = PackedStringArray(["porta_destrancada"]), text = "Miau! (A porta está aberta. Vamos!)"}),
			_act({unless_flags = PackedStringArray(["chave_pega"]), text = "Miau. (O gato olha fixo para a biblioteca, à esquerda.)"}),
			_act({unless_flags = PackedStringArray(["gaveta_aberta"]), text = "Miau! (O gato arranha a gaveta da mesa.)"}),
			_act({unless_flags = PackedStringArray(["bilhete_b_pego"]), text = "Miau... (O gato tem medo do canto escuro do depósito.)"}),
			_act({unless_flags = PackedStringArray(["relogio_visto"]), text = "Miau. (Ele mexe a orelha, como se ouvisse um tique-taque.)"}),
			_act({text = "Miau! (O gato encara o cadeado da porta.)"})]))
	gato.walk_point = Vector2(455, 280)
	_poly(gato, gato.polygon, Color(0.5, 0.5, 0.55))
	_poly(gato, PackedVector2Array([Vector2(498, 266), Vector2(520, 258), Vector2(522, 262), Vector2(500, 270)]), Color(0.45, 0.45, 0.5))
	_poly(gato, _circle(Vector2(479, 236), 1.6, 6), Color(0.9, 0.9, 0.3))
	_poly(gato, _circle(Vector2(486, 236), 1.6, 6), Color(0.9, 0.9, 0.3))
	_exit_arrow(esc, "Biblioteca", true, rooms + "biblioteca.tscn", "direita")
	_exit_arrow(esc, "Depósito", false, rooms + "deposito.tscn", "esquerda")
	_save(esc, rooms + "escritorio.tscn")

	# Biblioteca.
	var bib := _room("Biblioteca", Color(0.32, 0.22, 0.3), Color(0.35, 0.25, 0.22), [_rect(436, 222, 88, 26)],
		{"direita": Vector2(580, 272)})
	bg = bib.get_node("Fundo")
	var livros := _hotspot(bib, "Livros", PackedVector2Array([Vector2(40, 40), Vector2(250, 40), Vector2(250, 204), Vector2(40, 204)]),
		_obj("Estante", "Livros velhos. Nenhum parece especial.", ObjectData.Verb.LOOK))
	_poly(livros, _rect(36, 36, 218, 170), Color(0.3, 0.18, 0.1))
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	for row in 4:
		var x := 42.0
		while x < 240.0:
			var w := rng.randf_range(7, 14)
			var h := rng.randf_range(26, 36)
			_poly(livros, _rect(x, 40 + row * 41 + (38 - h), w, h), Color.from_hsv(rng.randf(), 0.5, 0.6))
			x += w + 1
		_poly(livros, _rect(36, 78 + row * 41, 218, 4), Color(0.22, 0.13, 0.07))
	# Relógio.
	var rel := _hotspot(bib, "Relogio", _circle(Vector2(360, 80), 26, 12),
		_obj("Relógio", "Um relógio de parede. Não faz tique-taque.", ObjectData.Verb.USE, [],
			[_act({closeup = cl + "relogio.tscn"})]))
	rel.walk_point = Vector2(360, 228)
	_poly(rel, _circle(Vector2(360, 80), 28, 20), Color(0.4, 0.25, 0.1))
	_poly(rel, _circle(Vector2(360, 80), 23, 20), Color(0.95, 0.93, 0.85))
	_poly(rel, _hand(Vector2(360, 80), 252.5, 12, 2.5), Color.BLACK)
	_poly(rel, _hand(Vector2(360, 80), 150, 18, 1.5), Color.BLACK)
	# Mesinha com vaso (polígono irregular).
	_poly(bg, _rect(432, 205, 96, 8), Color(0.45, 0.28, 0.15), "Mesinha")
	_poly(bg, _rect(440, 213, 6, 34), Color(0.4, 0.25, 0.12), "Perna1")
	_poly(bg, _rect(514, 213, 6, 34), Color(0.4, 0.25, 0.12), "Perna2")
	var vaso_pts := PackedVector2Array([Vector2(470, 150), Vector2(486, 150), Vector2(484, 158), Vector2(496, 172),
		Vector2(498, 190), Vector2(490, 204), Vector2(466, 204), Vector2(458, 190), Vector2(460, 172), Vector2(472, 158)])
	var vaso := _hotspot(bib, "Vaso", vaso_pts, _obj("Vaso", "", ObjectData.Verb.TAKE,
		[_act({unless_flags = PackedStringArray(["chave_pega"]), text = "Um vaso azul. Algo faz barulho lá dentro."}),
		_act({text = "Um vaso azul, vazio."})],
		[_act({unless_flags = PackedStringArray(["chave_pega"]), give_item = chave, set_flags = PackedStringArray(["chave_pega"]),
			text = "Tinha uma chave pequena dentro do vaso!"}),
		_act({text = "O vaso está vazio agora."})]))
	vaso.walk_point = Vector2(478, 262)
	_poly(vaso, vaso_pts, Color(0.25, 0.4, 0.75))
	_poly(vaso, _rect(462, 176, 32, 5), Color(0.9, 0.8, 0.4))
	_exit_arrow(bib, "Escritório", false, rooms + "escritorio.tscn", "esquerda")
	_save(bib, rooms + "biblioteca.tscn")

	# Depósito.
	var dep := _room("Depósito", Color(0.25, 0.25, 0.22), Color(0.3, 0.3, 0.28), [_rect(110, 222, 100, 34), _rect(250, 214, 70, 22)],
		{"esquerda": Vector2(60, 272)})
	bg = dep.get_node("Fundo")
	for i in 3:
		_poly(bg, _rect(250 + i * 6, 150 - i * 30 + 60, 60, 30), Color(0.6, 0.45, 0.25).darkened(i * 0.1), "Caixa%d" % i)
	_poly(bg, _rect(40, 60, 160, 6), Color(0.35, 0.3, 0.25), "Prateleira")
	_poly(bg, _rect(50, 36, 30, 24), Color(0.55, 0.4, 0.2), "Lata1")
	_poly(bg, _rect(120, 40, 40, 20), Color(0.5, 0.5, 0.55), "Lata2")
	var caixa := _hotspot(dep, "CaixaFerramentas", PackedVector2Array([Vector2(118, 222), Vector2(202, 222), Vector2(202, 252), Vector2(118, 252)]),
		_obj("Caixa de ferramentas", "Uma caixa de ferramentas vermelha.", ObjectData.Verb.USE, [],
			[_act({closeup = cl + "caixa.tscn"})]))
	caixa.walk_point = Vector2(160, 268)
	_poly(caixa, caixa.polygon, Color(0.75, 0.18, 0.15))
	_poly(caixa, _rect(146, 212, 28, 10), Color(0.3, 0.3, 0.3))
	# Canto escuro.
	var canto_pts := PackedVector2Array([Vector2(470, 0), Vector2(640, 0), Vector2(640, 250), Vector2(560, 236), Vector2(500, 200), Vector2(480, 120)])
	var canto := _hotspot(dep, "Canto", canto_pts, _obj("Canto escuro", "", ObjectData.Verb.LOOK,
		[_act({if_flags = PackedStringArray(["canto_iluminado"]), text = "Só poeira e teias agora."}),
		_act({text = "Escuro demais para ver alguma coisa."})], [],
		[_use(acesa, _act({unless_flags = PackedStringArray(["canto_iluminado"]), give_item = meia_b,
			set_flags = PackedStringArray(["canto_iluminado", "bilhete_b_pego"]), text = "A luz mostra um pedaço de papel no canto!"})),
		_use(lanterna, _act({text = "A lanterna está sem pilha."}))]))
	canto.walk_point = Vector2(540, 262)
	var escuro := FlagToggle.new()
	escuro.name = "Escuro"
	escuro.flag = "canto_iluminado"
	escuro.show_when_set = false
	canto.add_child(escuro)
	_poly(escuro, canto_pts, Color(0.02, 0.02, 0.03, 0.92))
	var teia := FlagToggle.new()
	teia.name = "Teia"
	teia.flag = "canto_iluminado"
	canto.add_child(teia)
	for i in 4:
		_poly(teia, PackedVector2Array([Vector2(640, 0), Vector2(600 - i * 12, 40 + i * 8), Vector2(602 - i * 12, 42 + i * 8)]), Color(0.8, 0.8, 0.8, 0.6))
	_exit_arrow(dep, "Escritório", true, rooms + "escritorio.tscn", "direita")
	_save(dep, rooms + "deposito.tscn")

	# Closes.
	var gv := _closeup("Gaveta", Color(0.45, 0.28, 0.16))
	_poly(gv, _rect(146, 56, 348, 188), Color(0.3, 0.18, 0.1))
	var lt := _hotspot(gv, "Lanterna", _rect(190, 120, 120, 40),
		_obj("Lanterna", "Uma lanterna.", ObjectData.Verb.TAKE, [],
			[_act({give_item = lanterna, set_flags = PackedStringArray(["lanterna_pega"]), text = "Peguei a lanterna. Não acende: está sem pilha."})]),
		"lanterna_pega")
	_icon_poly(lt, lanterna, Vector2(250, 140), 110)
	var ba := _hotspot(gv, "BilheteA", _rect(350, 100, 80, 70),
		_obj("Pedaço de papel", "Um bilhete rasgado.", ObjectData.Verb.TAKE, [],
			[_act({give_item = meia_a, set_flags = PackedStringArray(["bilhete_a_pego"]), text = "Metade de um bilhete: \"A senha é a hora...\""})]),
		"bilhete_a_pego")
	_icon_poly(ba, meia_a, Vector2(390, 135), 70)
	_save(gv, cl + "gaveta.tscn")

	var cx := _closeup("Caixa de ferramentas", Color(0.6, 0.15, 0.12))
	_poly(cx, _rect(146, 56, 348, 188), Color(0.2, 0.2, 0.22))
	var chave_inglesa := _hotspot(cx, "ChaveInglesa", _rect(170, 90, 170, 40),
		_obj("Chave inglesa", "Uma chave inglesa. Não ajuda agora.", ObjectData.Verb.LOOK))
	_poly(chave_inglesa, _rect(190, 104, 130, 12), Color(0.6, 0.6, 0.65))
	_poly(chave_inglesa, _circle(Vector2(320, 110), 18, 10), Color(0.6, 0.6, 0.65))
	_poly(chave_inglesa, _rect(322, 104, 20, 12), Color(0.2, 0.2, 0.22))
	var pl := _hotspot(cx, "Pilhas", _rect(350, 150, 90, 70),
		_obj("Pilhas", "Duas pilhas.", ObjectData.Verb.TAKE, [],
			[_act({give_item = pilhas, set_flags = PackedStringArray(["pilhas_pegas"]), text = "Peguei as pilhas."})]),
		"pilhas_pegas")
	_icon_poly(pl, pilhas, Vector2(395, 185), 70)
	_save(cx, cl + "caixa.tscn")

	var rc := _closeup("Relógio", Color(0.32, 0.22, 0.3))
	var face := _hotspot(rc, "Mostrador", _circle(Vector2(320, 150), 90, 20),
		_obj("Mostrador", "", ObjectData.Verb.LOOK,
			[_act({text = "Os ponteiros pararam às 8:25.", journal = "O relógio da biblioteca parou às 8:25.", set_flags = PackedStringArray(["relogio_visto"])})],
			[_act({text = "Os ponteiros pararam às 8:25.", journal = "O relógio da biblioteca parou às 8:25.", set_flags = PackedStringArray(["relogio_visto"])})]))
	_poly(face, _circle(Vector2(320, 150), 100, 32), Color(0.4, 0.25, 0.1))
	_poly(face, _circle(Vector2(320, 150), 90, 32), Color(0.95, 0.93, 0.85))
	for h in 12:
		var d := Vector2(sin(TAU * h / 12.0), -cos(TAU * h / 12.0))
		_poly(face, _circle(Vector2(320, 150) + d * 78, 4.0 if h % 3 == 0 else 2.0, 8), Color(0.2, 0.15, 0.1))
	_poly(face, _hand(Vector2(320, 150), 252.5, 48, 6), Color(0.1, 0.1, 0.1))
	_poly(face, _hand(Vector2(320, 150), 150, 70, 4), Color(0.1, 0.1, 0.1))
	_poly(face, _circle(Vector2(320, 150), 6, 10), Color(0.6, 0.15, 0.1))
	_save(rc, cl + "relogio.tscn")

	var kp := Keypad.new()
	kp.name = "Cadeado"
	kp.room_name = "Cadeado"
	kp.closeup = true
	kp.code = "0825"
	kp.open_action = _act({text = "Clique! O cadeado abriu.", set_flags = PackedStringArray(["porta_destrancada"]), close_closeup = true})
	_save(kp, cl + "cadeado.tscn")

	# Cena principal (Adventure).
	var adv := Adventure.new()
	adv.name = "SalaDeFuga"
	adv.start_room = rooms + "escritorio.tscn"
	adv.start_entry = "inicio"
	adv.menu_scene = MENU
	var r1 := RecipeData.new()
	r1.a = lanterna
	r1.b = pilhas
	r1.result = acesa
	r1.text = "Coloquei as pilhas. A lanterna acendeu!"
	var r2 := RecipeData.new()
	r2.a = meia_a
	r2.b = meia_b
	r2.result = bilhete
	r2.text = "As duas metades formam um bilhete inteiro."
	adv.recipes.assign([r1, r2])
	_save(adv, ESC + "escape_room.tscn")


## Ponteiro de relógio (ângulo em graus, 0 = 12 horas).
func _hand(c: Vector2, deg: float, length: float, width: float) -> PackedVector2Array:
	var d := Vector2(sin(deg_to_rad(deg)), -cos(deg_to_rad(deg)))
	var n := Vector2(-d.y, d.x) * width / 2.0
	return PackedVector2Array([c + n - d * 4, c + d * length + n * 0.4, c + d * length - n * 0.4, c - n - d * 4])


## Desenha o ícone do item com Polygon2D (para closes).
func _icon_poly(parent: Node, it: ItemData, at: Vector2, size: float) -> void:
	for i in it.icon_polygons.size():
		var pts := PackedVector2Array()
		for p in it.icon_polygons[i]:
			pts.append(at + p * size / 2.0)
		_poly(parent, pts, it.icon_colors[mini(i, it.icon_colors.size() - 1)])


# --- Objetos escondidos ---

func _build_hidden_objects() -> void:
	var star := PackedVector2Array()
	for i in 10:
		var r := 1.0 if i % 2 == 0 else 0.42
		var a := -PI / 2 + TAU * i / 10.0
		star.append(Vector2(cos(a), sin(a)) * r)
	# Lua crescente: metade esquerda de um círculo + curva de volta por dentro.
	var moon := PackedVector2Array()
	for i in 13:
		var a := PI / 2 + PI * i / 12.0
		moon.append(Vector2(cos(a), sin(a)) * 0.9)
	for i in range(1, 12):
		var t := PI * i / 12.0
		moon.append(Vector2(-0.4 * sin(t), -0.9 * cos(t)))
	var defs := [
		["maca", "Maçã", [_circle(Vector2(0, 0.1), 0.75, 12), _rect(-0.06, -0.85, 0.12, 0.3),
			PackedVector2Array([Vector2(0.05, -0.65), Vector2(0.55, -0.85), Vector2(0.3, -0.55)])],
			[Color(0.85, 0.15, 0.15), Color(0.4, 0.25, 0.1), Color(0.3, 0.7, 0.2)]],
		["xicara", "Xícara", [PackedVector2Array([Vector2(-0.75, -0.5), Vector2(0.45, -0.5), Vector2(0.35, 0.6), Vector2(-0.65, 0.6)]),
			_circle(Vector2(0.6, 0.0), 0.28, 10)], [Color(0.95, 0.95, 0.95), Color(0.85, 0.85, 0.85)]],
		["estrela", "Estrela", [star], [Color(1, 0.85, 0.2)]],
		["lua", "Lua", [moon], [Color(0.95, 0.95, 0.7)]],
		["sino", "Sino", [PackedVector2Array([Vector2(-0.15, -0.9), Vector2(0.15, -0.9), Vector2(0.45, -0.5), Vector2(0.55, 0.4),
			Vector2(0.85, 0.6), Vector2(-0.85, 0.6), Vector2(-0.55, 0.4), Vector2(-0.45, -0.5)]), _circle(Vector2(0, 0.75), 0.2, 8)],
			[Color(0.9, 0.7, 0.2), Color(0.6, 0.45, 0.1)]],
		["peixe", "Peixe", [_circle(Vector2(-0.15, 0), 0.65, 14, 0.38),
			PackedVector2Array([Vector2(0.4, 0), Vector2(0.95, -0.45), Vector2(0.95, 0.45)])],
			[Color(1, 0.55, 0.15), Color(0.9, 0.45, 0.1)]],
		["folha", "Folha", [PackedVector2Array([Vector2(0, -0.95), Vector2(0.45, -0.4), Vector2(0.5, 0.2), Vector2(0, 0.8),
			Vector2(-0.5, 0.2), Vector2(-0.45, -0.4)]), _rect(-0.04, -0.6, 0.08, 1.5)],
			[Color(0.3, 0.75, 0.25), Color(0.2, 0.45, 0.15)]],
		["cogumelo", "Cogumelo", [_rect(-0.22, -0.1, 0.44, 0.9),
			PackedVector2Array([Vector2(-0.9, 0.0), Vector2(-0.7, -0.5), Vector2(-0.3, -0.8), Vector2(0.3, -0.8), Vector2(0.7, -0.5), Vector2(0.9, 0.0)]),
			_circle(Vector2(-0.35, -0.4), 0.12, 8), _circle(Vector2(0.3, -0.5), 0.12, 8)],
			[Color(0.95, 0.9, 0.75), Color(0.85, 0.2, 0.2), Color.WHITE]],
		["vela", "Vela", [_rect(-0.3, -0.3, 0.6, 1.2),
			PackedVector2Array([Vector2(0, -0.95), Vector2(0.18, -0.6), Vector2(0, -0.4), Vector2(-0.18, -0.6)])],
			[Color(0.95, 0.95, 0.9), Color(1, 0.6, 0.1)]],
		["ampulheta", "Ampulheta", [_rect(-0.6, -0.95, 1.2, 0.15), _rect(-0.6, 0.8, 1.2, 0.15),
			PackedVector2Array([Vector2(-0.45, -0.8), Vector2(0.45, -0.8), Vector2(0.08, 0), Vector2(0.45, 0.8), Vector2(-0.45, 0.8), Vector2(-0.08, 0)])],
			[Color(0.5, 0.3, 0.15), Color(0.5, 0.3, 0.15), Color(0.95, 0.85, 0.55)]],
	]
	# Lugares possíveis (3 por objeto, todos diferentes).
	var spots := [
		[Vector2(70, 60), Vector2(330, 250), Vector2(560, 180)],
		[Vector2(150, 140), Vector2(420, 70), Vector2(250, 270)],
		[Vector2(500, 40), Vector2(90, 230), Vector2(380, 160)],
		[Vector2(220, 40), Vector2(600, 260), Vector2(300, 100)],
		[Vector2(460, 140), Vector2(40, 150), Vector2(180, 210)],
		[Vector2(600, 110), Vector2(270, 180), Vector2(130, 280)],
		[Vector2(360, 30), Vector2(500, 230), Vector2(40, 270)],
		[Vector2(560, 60), Vector2(200, 100), Vector2(440, 270)],
		[Vector2(120, 30), Vector2(400, 220), Vector2(620, 200)],
		[Vector2(290, 50), Vector2(520, 290), Vector2(80, 110)],
	]
	var game := HiddenObjectGame.new()
	game.name = "ObjetosEscondidos"
	game.menu_scene = MENU
	# Cenário: sótão bagunçado.
	var bg := Node2D.new()
	bg.name = "Cenario"
	game.add_child(bg)
	_poly(bg, _rect(0, 0, 640, 360), Color(0.3, 0.24, 0.2), "Parede")
	_poly(bg, _rect(0, 200, 640, 160), Color(0.38, 0.28, 0.2), "Chao")
	_poly(bg, PackedVector2Array([Vector2(0, 0), Vector2(320, 0), Vector2(0, 90)]), Color(0.22, 0.17, 0.14), "Telhado1")
	_poly(bg, PackedVector2Array([Vector2(320, 0), Vector2(640, 0), Vector2(640, 90)]), Color(0.22, 0.17, 0.14), "Telhado2")
	_poly(bg, _circle(Vector2(320, 60), 28, 16), Color(0.5, 0.6, 0.75), "Janela")
	_poly(bg, _rect(30, 80, 200, 8), Color(0.45, 0.3, 0.18), "Prateleira1")
	_poly(bg, _rect(410, 100, 210, 8), Color(0.45, 0.3, 0.18), "Prateleira2")
	_poly(bg, _rect(150, 220, 260, 70), Color(0.5, 0.18, 0.18), "Tapete")
	_poly(bg, _rect(340, 180, 120, 12), Color(0.45, 0.3, 0.18), "Mesa")
	_poly(bg, _rect(20, 180, 90, 110), Color(0.4, 0.27, 0.15), "Bau")
	_poly(bg, _rect(530, 210, 100, 80), Color(0.35, 0.3, 0.3), "Caixote")
	# Bagunça (formas que distraem).
	var deco := Node2D.new()
	deco.name = "Baguncca"
	game.add_child(deco)
	var rng := RandomNumberGenerator.new()
	rng.seed = 42
	for i in 90:
		var c := Vector2(rng.randf_range(10, 630), rng.randf_range(20, 295))
		var r := rng.randf_range(5, 14)
		var col := Color.from_hsv(rng.randf(), rng.randf_range(0.2, 0.6), rng.randf_range(0.35, 0.75))
		var pts: PackedVector2Array
		match i % 3:
			0: pts = _circle(c, r, rng.randi_range(3, 7))
			1: pts = _rect(c.x - r, c.y - r * 0.5, r * 2, r)
			_: pts = PackedVector2Array([c + Vector2(-r, r), c + Vector2(r, r), c + Vector2(r * 0.3, -r)])
		_poly(deco, pts, col)
	var targets := Node2D.new()
	targets.name = "Objetos"
	game.add_child(targets)
	for i in defs.size():
		var d: Array = defs[i]
		var it := _item(HID, d[0], d[1], "", d[2], d[3])
		var t := HiddenTarget.new()
		t.name = (d[0] as String).capitalize()
		t.item = it
		t.position = spots[i][0]
		targets.add_child(t)
		for j in 3:
			var m := Marker2D.new()
			m.name = "Lugar%d" % (j + 1)
			m.position = spots[i][j] - spots[i][0]
			t.add_child(m)
	_save(game, HID + "hidden_objects.tscn")
