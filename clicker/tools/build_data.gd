extends SceneTree
# Gera os dados (.tres) e a cena principal. SOBRESCREVE o que existe.
# godot --headless --path . -s res://tools/build_data.gd
# Depois de gerar, ajuste os valores direto nos .tres pelo editor.

# [id, nome, descrição, cor, lados, preço base, produção base]
const GENS := [
	["picareta", "Picareta", "Bate na rocha sozinha.", Color(0.75, 0.75, 0.8), 3, 10.0, 0.2],
	["mineiro", "Mineiro", "Alguém que gosta de cavar.", Color(0.95, 0.65, 0.3), 0, 120.0, 1.5],
	["carrinho", "Carrinho", "Leva os cristais para fora da mina.", Color(0.7, 0.45, 0.3), 4, 1.5e3, 12.0],
	["broca", "Broca", "Perfura veios profundos.", Color(0.9, 0.85, 0.3), 5, 2e4, 90.0],
	["escavadeira", "Escavadeira", "Move montanhas inteiras.", Color(1.0, 0.55, 0.2), 6, 3e5, 700.0],
	["refinaria", "Refinaria", "Transforma pó em cristal.", Color(0.5, 0.9, 0.6), 7, 5e6, 6e3],
	["laboratorio", "Laboratório", "Cristais criados do nada.", Color(0.7, 0.5, 1.0), 8, 8e7, 5e4],
	["portal", "Portal estelar", "Traz cristais de outros mundos.", Color(1.0, 0.45, 0.75), 0, 1.2e9, 4.5e5],
]

const TIERS := [["II", 10, 20.0, 2.0], ["III", 25, 250.0, 2.0], ["IV", 50, 5000.0, 3.0], ["V", 100, 5e5, 4.0]]

var gens: Dictionary = {}


func _init() -> void:
	for d in ["res://data/generators", "res://data/upgrades", "res://data/achievements", "res://data/bonuses"]:
		DirAccess.make_dir_recursive_absolute(d)
	var config := EconomyConfig.new()
	var gen_list: Array[GeneratorData] = []
	for row: Array in GENS:
		var g := GeneratorData.new()
		g.id = row[0]
		g.display_name = row[1]
		g.description = row[2]
		g.color = row[3]
		g.icon_sides = row[4]
		g.base_cost = row[5]
		g.base_production = row[6]
		g.cost_growth = 1.15
		gen_list.append(_save(g, "res://data/generators/%s.tres" % g.id))
		gens[g.id] = gen_list.back()
	config.generators = gen_list

	var ups: Array[UpgradeData] = []
	var U := UpgradeData
	ups.append(_up("luvas", "Luvas grossas", 50, U.Effect.CLICK_MULT, 2, null, U.Unlock.CLICKS, 10))
	ups.append(_up("martelo", "Martelo de aço", 2e3, U.Effect.CLICK_MULT, 2, null, U.Unlock.CLICKS, 100))
	ups.append(_up("diamante", "Ponta de diamante", 1e5, U.Effect.CLICK_MULT, 3, null, U.Unlock.RUN_EARNED, 5e4))
	ups.append(_up("tita", "Mão de titã", 1e7, U.Effect.CLICK_MULT, 3, null, U.Unlock.RUN_EARNED, 5e6))
	ups.append(_up("eco", "Eco do cristal", 5e4, U.Effect.CLICK_FROM_PPS, 0.01, null, U.Unlock.CLICKS, 300))
	ups.append(_up("ressonancia", "Ressonância", 5e7, U.Effect.CLICK_FROM_PPS, 0.02, null, U.Unlock.RUN_EARNED, 1e7))
	ups.append(_up("mapa", "Mapa geológico", 1e6, U.Effect.ALL_MULT, 1.5, null, U.Unlock.RUN_EARNED, 5e5))
	ups.append(_up("lapidacao", "Lapidação", 1e9, U.Effect.ALL_MULT, 2, null, U.Unlock.RUN_EARNED, 5e8))
	ups.append(_up("fusao", "Fusão estelar", 1e12, U.Effect.ALL_MULT, 2, null, U.Unlock.RUN_EARNED, 5e11))
	for g: GeneratorData in gen_list:
		for t: Array in TIERS:
			var u := _up("%s_%s" % [g.id, str(t[0]).to_lower()], "%s %s" % [g.display_name, t[0]],
				g.base_cost * float(t[2]), U.Effect.GENERATOR_MULT, t[3], g, U.Unlock.GENERATOR_OWNED, t[1])
			u.color = g.color
			ups.append(u)
	for u in ups:
		_save(u, "res://data/upgrades/%s.tres" % u.id)
	config.upgrades = ups
	_save(config, "res://data/config.tres")
	config = load("res://data/config.tres")

	var A := AchievementData.Kind
	var achs: Array[AchievementData] = []
	achs.append(_ach("clique1", "Primeira batida", "Clique 1 vez", A.CLICKS, 1))
	achs.append(_ach("clique100", "Dedo ligeiro", "Clique 100 vezes", A.CLICKS, 100))
	achs.append(_ach("clique1000", "Dedo de aço", "Clique 1.000 vezes", A.CLICKS, 1000))
	achs.append(_ach("ganho1k", "Primeiro punhado", "Ganhe 1 mil cristais no total", A.LIFETIME_EARNED, 1e3))
	achs.append(_ach("ganho1m", "Milionário", "Ganhe 1 milhão no total", A.LIFETIME_EARNED, 1e6))
	achs.append(_ach("ganho1b", "Bilionário", "Ganhe 1 bilhão no total", A.LIFETIME_EARNED, 1e9))
	achs.append(_ach("ganho1t", "Trilionário", "Ganhe 1 trilhão no total", A.LIFETIME_EARNED, 1e12))
	achs.append(_ach("pps10", "Mina em marcha", "Produza 10 por segundo", A.PPS, 10))
	achs.append(_ach("pps1k", "Fábrica de brilho", "Produza 1 mil por segundo", A.PPS, 1e3))
	achs.append(_ach("pps1m", "Chuva de cristais", "Produza 1 milhão por segundo", A.PPS, 1e6))
	var a := _ach("picareta50", "Mar de picaretas", "Tenha 50 picaretas", A.GENERATOR_OWNED, 50)
	a.generator = gens["picareta"]
	achs.append(a)
	achs.append(_ach("gens100", "Empresa de mineração", "Tenha 100 geradores", A.TOTAL_OWNED, 100))
	achs.append(_ach("ups10", "Sempre melhorando", "Compre 10 melhorias numa rodada", A.UPGRADES, 10))
	achs.append(_ach("combo25", "Em chamas", "Faça um combo de 25", A.COMBO, 25))
	achs.append(_ach("combo60", "Imparável", "Faça um combo de 60", A.COMBO, 60))
	achs.append(_ach("bonus1", "Estrela da sorte", "Clique em 1 bônus", A.BONUSES, 1))
	achs.append(_ach("bonus10", "Caçador de estrelas", "Clique em 10 bônus", A.BONUSES, 10))
	achs.append(_ach("prestigio1", "Recomeço", "Recomece uma vez (prestígio)", A.PRESTIGES, 1))
	achs.append(_ach("tempo1h", "Dedicação", "Jogue por 1 hora", A.PLAY_TIME, 3600))
	for x in achs:
		_save(x, "res://data/achievements/%s.tres" % x.id)

	var bonuses: Array[BonusKind] = []
	bonuses.append(_bonus("frenesi", "Frenesi", Color(1.0, 0.8, 0.2), 3.0, 7.0, 1.0, 30.0, 0.0))
	bonuses.append(_bonus("dedo_ouro", "Dedo de ouro", Color(1.0, 0.55, 0.25), 1.5, 1.0, 10.0, 15.0, 0.0))
	bonuses.append(_bonus("sorte", "Sorte grande", Color(0.6, 1.0, 0.5), 2.0, 1.0, 1.0, 0.0, 600.0))
	for b in bonuses:
		_save(b, "res://data/bonuses/%s.tres" % b.id)

	_build_scene(config, achs, bonuses)
	print("dados e cena gerados")
	quit()


func _up(id: String, title: String, cost: float, effect: int, value: float, gen: GeneratorData,
		unlock: int, unlock_value: float) -> UpgradeData:
	var u := UpgradeData.new()
	u.id = id
	u.display_name = title
	u.cost = cost
	u.effect = effect as UpgradeData.Effect
	u.value = value
	u.generator = gen
	u.unlock = unlock as UpgradeData.Unlock
	u.unlock_value = unlock_value
	u.color = Color(1.0, 0.85, 0.35) if gen == null else gen.color
	return u


func _ach(id: String, title: String, desc: String, kind: int, value: float) -> AchievementData:
	var a := AchievementData.new()
	a.id = id
	a.display_name = title
	a.description = desc
	a.kind = kind as AchievementData.Kind
	a.value = value
	return a


func _bonus(id: String, title: String, color: Color, weight: float, prod: float, click: float,
		duration: float, instant: float) -> BonusKind:
	var b := BonusKind.new()
	b.id = id
	b.title = title
	b.color = color
	b.weight = weight
	b.prod_mult = prod
	b.click_mult = click
	b.duration = duration
	b.instant_seconds = instant
	return b


func _save(res: Resource, path: String) -> Resource:
	var err := ResourceSaver.save(res, path)
	if err != OK:
		push_error("falhou %s: %s" % [path, error_string(err)])
	res.take_over_path(path)
	return res


func _build_scene(config: EconomyConfig, achs: Array[AchievementData], bonuses: Array[BonusKind]) -> void:
	var root := Control.new()
	root.name = "Main"
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	# o script entra depois, no texto (main.gd usa o autoload Sfx, que não existe aqui)

	var eco := Economy.new()
	eco.name = "Economy"
	eco.config = config
	var save := SaveSystem.new()
	save.name = "SaveSystem"
	save.economy = eco
	var tracker := AchievementTracker.new()
	tracker.name = "AchievementTracker"
	tracker.economy = eco
	tracker.achievements = achs
	var combo := ComboCounter.new()
	combo.name = "ComboCounter"
	var ui := Control.new()
	ui.name = "UIRoot"
	ui.set_anchors_preset(Control.PRESET_FULL_RECT)
	ui.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var shake := ScreenShake.new()
	shake.name = "ScreenShake"
	shake.target = ui
	var particles := BurstParticles.new()
	particles.name = "BurstParticles"
	var floating := FloatingText.new()
	floating.name = "FloatingText"
	floating.set_anchors_preset(Control.PRESET_FULL_RECT)
	floating.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var spawner := BonusSpawner.new()
	spawner.name = "BonusSpawner"
	spawner.kinds = bonuses
	spawner.set_anchors_preset(Control.PRESET_FULL_RECT)
	spawner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var toast := Toast.new()
	toast.name = "Toast"
	toast.set_anchors_preset(Control.PRESET_FULL_RECT)
	toast.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var popup := OfflinePopup.new()
	popup.name = "OfflinePopup"
	popup.set_anchors_preset(Control.PRESET_FULL_RECT)
	popup.visible = false
	var dbg := DebugKeys.new()
	dbg.name = "DebugKeys"
	dbg.economy = eco
	dbg.save_system = save
	dbg.bonus_spawner = spawner

	for n: Node in [eco, save, tracker, combo, shake, dbg, ui, particles, floating, spawner, toast, popup]:
		root.add_child(n)
		n.owner = root
	var ps := PackedScene.new()
	var err := ps.pack(root)
	if err != OK:
		push_error("pack: " + error_string(err))
	print("cena: ", error_string(ResourceSaver.save(ps, "res://game/main.tscn")))
	root.free()
	_attach_script("res://game/main.tscn", "res://game/main.gd", {
		"economy": "Economy", "save_system": "SaveSystem", "tracker": "AchievementTracker",
		"combo": "ComboCounter", "shake": "ScreenShake", "spawner": "BonusSpawner",
		"floating": "FloatingText", "particles": "BurstParticles", "toast": "Toast",
		"debug_keys": "DebugKeys", "offline_popup": "OfflinePopup", "ui_root": "UIRoot"})


## Põe o script no nó raiz e preenche os @export de nós (NodePath) direto no texto.
func _attach_script(scene: String, script: String, refs: Dictionary) -> void:
	var text := FileAccess.get_file_as_string(scene)
	var ext := '[ext_resource type="Script" path="%s" id="main_script"]\n' % script
	var first := text.find("[ext_resource")
	if first == -1:
		first = text.find("[sub_resource")
	if first == -1:
		first = text.find("[node")
	text = text.insert(first, ext)
	var node_start := text.find('[node name="Main"')
	var line_end := text.find("\n", node_start) + 1
	var paths := ", ".join(refs.keys().map(func(k: String) -> String: return '"%s"' % k))
	var header_end := line_end - 2  # antes do "]"
	text = text.insert(header_end, " node_paths=PackedStringArray(%s)" % paths)
	line_end = text.find("\n", node_start) + 1
	var props := "script = ExtResource(\"main_script\")\n"
	for k in refs:
		props += '%s = NodePath("%s")\n' % [k, refs[k]]
	text = text.insert(line_end, props)
	var f := FileAccess.open(scene, FileAccess.WRITE)
	f.store_string(text)
