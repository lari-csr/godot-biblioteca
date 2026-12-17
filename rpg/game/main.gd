extends Node2D
## Demo: vila com loja, ferreiro, dois NPCs com missões, baú e campos com inimigos.
## Monta o mundo e liga os sistemas por sinais. Sons e mensagens ficam aqui.

const NPC_PATHS: Array[String] = ["res://data/npcs/marta.tres", "res://data/npcs/bruno.tres",
	"res://data/npcs/lia.tres", "res://data/npcs/tome.tres"]
const QUEST_IDS: Array[String] = ["gosma", "lobos", "recado", "carta", "seda"]
## [inimigo, posição, raio, nível mín, nível máx, quantidade]
const SPAWNS: Array = [
	["slime", Vector2(1720, 450), 120.0, 1, 2, 4],
	["lobo", Vector2(1950, 900), 140.0, 2, 4, 3],
	["aranha", Vector2(2200, 380), 110.0, 3, 5, 3],
]
## [item, quantidade, posição] soltos no chão no começo.
const GROUND_ITEMS: Array = [["erva", 2, Vector2(420, 500)], ["erva", 1, Vector2(860, 820)],
	["minerio", 2, Vector2(1180, 330)], ["pocao_vida", 1, Vector2(1450, 720)]]
## Interiores: [tipo, título, centro, tamanho, porta do prédio (lado de fora)].
## Ficam numa área separada do mapa (y 2200); a porta leva até lá com fade.
const INTERIORS: Array = [
	["casa", "Sua casa", Vector2(700, 2200), Vector2(520, 340), Vector2(220, 270)],
	["loja", "Loja da Marta", Vector2(2200, 2200), Vector2(640, 380), Vector2(590, 260)],
	["forja", "Forja do Bruno", Vector2(3700, 2200), Vector2(640, 380), Vector2(990, 260)],
	["taverna", "Taverna", Vector2(5200, 2200), Vector2(760, 440), Vector2(330, 1100)],
	["npc", "Casa da Lia", Vector2(6700, 2200), Vector2(480, 320), Vector2(790, 1110)],
	["npc", "Casa do Tomé", Vector2(8200, 2200), Vector2(480, 320), Vector2(1110, 1110)],
]
const DEBUG_EQUIP: Array[String] = ["espada_ferro", "capuz_couro", "anel_simples", "lamina_presa", "elmo_ferro",
	"cota_seda", "amuleto_presa", "espada_flamejante", "couraca_guardiao", "anel_arcano"]

@export var start_position: Vector2 = Vector2(600, 420)
## Onde acorda ao desmaiar.
@export var home_position: Vector2 = Vector2(600, 2260)
## Duração de cada metade do fade ao passar por uma porta.
@export var fade_time: float = 0.18
## Fração das moedas perdida ao desmaiar.
@export var death_gold_loss: float = 0.1

@onready var player: Player = $Player

var clock: GameClock
var reputation: Reputation
var quest_log: QuestLog
var save_game: SaveGame
var chest: Chest
var npcs: Array[Npc] = []
var tint: CanvasModulate

var ui: CanvasLayer
var hud: Hud
var character_window: CharacterWindow
var chest_window: ChestWindow
var shop_window: ShopWindow
var craft_window: CraftWindow
var skill_window: SkillWindow
var journal_window: JournalWindow
var talk_window: TalkWindow
var _open: GameWindow
var cam: Camera2D
var rooms: Array[Rect2] = []
var fade: ColorRect
var _in_door := false


func _ready() -> void:
	y_sort_enabled = true
	clock = GameClock.new()
	clock.name = "Clock"
	add_child(clock)
	reputation = Reputation.new()
	reputation.name = "Reputation"
	add_child(reputation)
	quest_log = QuestLog.new()
	quest_log.name = "QuestLog"
	quest_log.inventory = player.inventory
	quest_log.stats = player.stats
	quest_log.wallet = player.wallet
	quest_log.reputation = reputation
	for id in QUEST_IDS:
		quest_log.quests.append(load("res://data/quests/%s.tres" % id))
	add_child(quest_log)
	add_child(WorldMap.new())
	tint = CanvasModulate.new()
	add_child(tint)
	player.position = start_position
	cam = player.get_node("Camera2D")
	_build_interiors()
	_update_camera()
	_spawn_world()
	_build_ui()
	_connect()
	_new_game()


func _spawn_world() -> void:
	chest = Chest.new()
	chest.name = "Chest"
	chest.position = Vector2(880, 2090)   # dentro da sua casa
	add_child(chest)
	chest.opened.connect(func(c: Chest) -> void:
		chest_window.open_chest(c.inventory)
		_show(chest_window))
	for path in NPC_PATHS:
		var n := Npc.new()
		n.data = load(path)
		n.quest_log = quest_log
		n.clock = clock
		add_child(n)
		n.talk_requested.connect(_talk)
		quest_log.npc_names[n.data.id] = n.data.display_name.get_slice(" (", 0)
		npcs.append(n)
	for s: Array in SPAWNS:
		var sp := EnemySpawner.new()
		sp.enemies.append(load("res://data/enemies/%s.tres" % s[0]))
		sp.position = s[1]
		sp.radius = s[2]
		sp.min_level = s[3]
		sp.max_level = s[4]
		sp.count = s[5]
		sp.spawned.connect(func(e: Enemy) -> void: e.died.connect(_on_enemy_died))
		add_child(sp)
	for g: Array in GROUND_ITEMS:
		_drop(ItemStack.create(_item(g[0]), g[1]), g[2])


func _build_interiors() -> void:
	for d: Array in INTERIORS:
		var room := Rect2(d[2] - d[3] / 2.0, d[3])
		rooms.append(room)
		var it := Interior.new()
		it.room = room
		it.kind = d[0]
		it.title = d[1]
		add_child(it)
		var outside: Vector2 = d[4]
		# porta de fora: no pé do prédio; leva para dentro
		var door_in := Door.new()
		door_in.position = outside + Vector2(0, 4)
		door_in.destination = it.entry_point()
		add_child(door_in)
		door_in.used.connect(_use_door)
		# porta de dentro: no vão da parede; leva para fora
		var door_out := Door.new()
		door_out.position = it.exit_point()
		door_out.destination = outside + Vector2(0, 40)
		door_out.show_mat = true
		door_out.label = "Sair"
		add_child(door_out)
		door_out.used.connect(_use_door)


## Fade para preto, teleporta, ajusta a câmera e volta.
func _use_door(door: Door, _body: Node2D) -> void:
	if _in_door:
		return
	_in_door = true
	player.set_physics_process(false)
	player.velocity = Vector2.ZERO
	var tw := create_tween()
	tw.tween_property(fade, "color:a", 1.0, fade_time)
	await tw.finished
	player.position = door.destination
	_update_camera()
	Sfx.play("open")
	tw = create_tween()
	tw.tween_property(fade, "color:a", 0.0, fade_time)
	await tw.finished
	player.set_physics_process(true)
	_in_door = false


## Interior onde o ponto está (Rect2 vazio se estiver na vila).
func _room_at(pos: Vector2) -> Rect2:
	for r in rooms:
		if r.grow(60).has_point(pos):
			return r
	return Rect2()


## Fora: câmera presa ao mapa. Dentro: centrada no cômodo.
func _update_camera() -> void:
	var r := _room_at(player.position)
	if r.has_area():
		var c := r.get_center()
		cam.limit_left = int(c.x - 640)
		cam.limit_right = int(c.x + 640)
		cam.limit_top = int(c.y - 360)
		cam.limit_bottom = int(c.y + 360)
	else:
		cam.limit_left = 0
		cam.limit_top = 0
		cam.limit_right = int(WorldMap.SIZE.x)
		cam.limit_bottom = int(WorldMap.SIZE.y)
	cam.reset_smoothing()


func _build_ui() -> void:
	ui = CanvasLayer.new()
	ui.layer = 10
	ui.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(ui)
	hud = Hud.new()
	ui.add_child(hud)
	fade = ColorRect.new()
	fade.color = Color(0, 0, 0, 0)
	fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fade.set_anchors_preset(Control.PRESET_FULL_RECT)
	ui.add_child(fade)
	hud.setup(player, clock, reputation, quest_log)
	character_window = CharacterWindow.new()
	ui.add_child(character_window)
	character_window.setup(player.stats, player.inventory, player.equipment, player.wallet)
	chest_window = ChestWindow.new()
	ui.add_child(chest_window)
	chest_window.setup(player.inventory, player.equipment)
	shop_window = ShopWindow.new()
	ui.add_child(shop_window)
	shop_window.setup(player.inventory, player.wallet, reputation, player.equipment)
	craft_window = CraftWindow.new()
	ui.add_child(craft_window)
	craft_window.setup(player.inventory, player.wallet, player.equipment)
	skill_window = SkillWindow.new()
	ui.add_child(skill_window)
	skill_window.setup(player.skill_tree, player.skill_bar, player.stats)
	journal_window = JournalWindow.new()
	ui.add_child(journal_window)
	journal_window.setup(quest_log)
	talk_window = TalkWindow.new()
	ui.add_child(talk_window)
	for w: GameWindow in [character_window, chest_window, shop_window, craft_window, skill_window, journal_window, talk_window]:
		w.closed.connect(_on_window_closed.bind(w))
	var keys := KeyRouter.new()
	keys.main = self
	ui.add_child(keys)
	save_game = SaveGame.new()
	save_game.name = "SaveGame"
	chest.inventory.set_meta("save_key", "chest")
	save_game.targets.assign([player.stats, player.inventory, player.equipment, player.wallet, player.skill_tree,
		player.skill_bar, quest_log, reputation, clock, chest.inventory])
	add_child(save_game)


func _connect() -> void:
	player.attacked.connect(func(hits: int) -> void: Sfx.play("hit" if hits > 0 else "swing", randf_range(0.9, 1.1)))
	player.hurt.connect(func(_a: float, dodged: bool) -> void: if not dodged: Sfx.play("hurt"))
	player.item_received.connect(func(s: ItemStack) -> void:
		hud.message("Pegou %s ×%d" % [s.item.display_name, s.count], s.item.rarity_color())
		Sfx.play("pickup"))
	player.skill_cast.connect(func(s: SkillData) -> void: Sfx.play("cast"))
	player.skill_bar.failed.connect(func(s: SkillData, why: String) -> void:
		hud.message("%s: %s" % [s.display_name, why], UiKit.BAD)
		Sfx.play("error"))
	player.item_used.connect(func(it: ItemData) -> void:
		hud.message("Usou %s" % it.display_name, UiKit.GOOD)
		Sfx.play("use"))
	player.stats.leveled_up.connect(func(l: int) -> void:
		hud.message("Subiu para o nível %d! +3 pontos de atributo (I) e +1 de habilidade (K)" % l, UiKit.GOLD)
		Sfx.play("level"))
	player.stats.died.connect(_on_player_died)
	player.status.applied.connect(func(e: StatusEffectData) -> void:
		hud.message(e.display_name + "!", e.color))
	quest_log.accepted.connect(func(q: QuestData) -> void:
		hud.message("Nova missão: " + q.title, UiKit.GOLD)
		Sfx.play("quest"))
	quest_log.objective_done.connect(func(q: QuestData, i: int) -> void:
		hud.message("✔ %s (%s)" % [q.objectives[i].describe(), q.title], UiKit.GOOD))
	quest_log.completed.connect(func(q: QuestData) -> void:
		hud.message("Missão concluída: %s · %s" % [q.title, q.rewards_text()], UiKit.GOLD)
		Sfx.play("quest"))
	reputation.changed.connect(func(v: int, _t: int) -> void:
		hud.message("Reputação com a vila: %d (%s)" % [v, reputation.tier_name()], Color(0.6, 0.85, 1.0)))
	character_window.item_activated.connect(_on_item_activated)
	for w in [shop_window, craft_window, skill_window]:
		w.message.connect(func(t: String, good: bool) -> void:
			hud.message(t, UiKit.GOOD if good else UiKit.BAD)
			Sfx.play("coin" if good and w == shop_window else ("craft" if good else "error")))
	save_game.saving.connect(func(d: Dictionary) -> void: d["player_pos"] = [player.position.x, player.position.y])
	save_game.loading.connect(func(d: Dictionary) -> void:
		var p: Array = d.get("player_pos", [start_position.x, start_position.y])
		player.position = Vector2(float(p[0]), float(p[1]))
		player.status.clear()
		_update_camera()
		for n in npcs:
			n.routine.snap())
	clock.minute_changed.connect(func(_h: int, _m: int) -> void: _update_tint())


func _new_game() -> void:
	player.equipment.equip(ItemStack.create(_item("espada_madeira")))
	player.equipment.equip(ItemStack.create(_item("tunica")))
	player.inventory.add_item(_item("pocao_vida"), 2)
	player.stats.full_restore()
	_update_tint()
	hud.message("Bem-vindo à vila! Fale com quem tem [!] na cabeça.", UiKit.GOLD)


# --- janelas ---

func _show(w: GameWindow) -> void:
	if _open and _open != w:
		var old := _open
		_open = null
		old.close()
	_open = w
	if not w.visible:
		w.open()
	get_tree().paused = true
	Sfx.play("open")


func _on_window_closed(w: GameWindow) -> void:
	if _open == w:
		_open = null
		get_tree().paused = false
		Sfx.play("close")


func toggle(w: GameWindow) -> void:
	if _open == w:
		w.close()
	else:
		_show(w)


func handle_key(event: InputEvent) -> bool:
	if event.is_action_pressed("cancel") and _open:
		_open.close()
	elif event.is_action_pressed("inventory"):
		toggle(character_window)
	elif event.is_action_pressed("skills"):
		toggle(skill_window)
	elif event.is_action_pressed("journal"):
		toggle(journal_window)
	elif event.is_action_pressed("quick_save"):
		save_game.save_game()
		hud.message("Jogo salvo (F9 carrega)", Color(0.6, 0.85, 1.0))
		Sfx.play("save")
	elif event.is_action_pressed("quick_load"):
		if _open:
			_open.close()
		if save_game.load_game():
			hud.message("Jogo carregado", Color(0.6, 0.85, 1.0))
			Sfx.play("save")
		else:
			hud.message("Nenhum jogo salvo (F5 salva)", UiKit.BAD)
	elif event.is_action_pressed("debug_give"):
		_debug_give()
	elif event.is_action_pressed("debug_time"):
		clock.advance(60.0)
		hud.message("Debug: +1 hora (%s)" % clock.time_text(), Color(1, 0.5, 0.5))
	else:
		return false
	return true


# --- conversa ---

func _talk(npc: Npc) -> void:
	quest_log.notify_talk(npc.data.id)
	_talk_menu(npc, "")


func _talk_menu(npc: Npc, text: String) -> void:
	var d := npc.data
	if text == "":
		text = d.line_for(reputation.tier())
	var options: Array = []
	for q in quest_log.ready_for(d.id):
		options.append(["[?] Entregar: " + q.title, _turn_in.bind(npc, q)])
	for q in quest_log.available_from(d.id):
		options.append(["[!] Missão: " + q.title, _offer.bind(npc, q)])
	for q in quest_log.active_for(d.id):
		options.append(["Sobre \"%s\"..." % q.title, _talk_menu.bind(npc, q.progress_text)])
	if d.role == NpcData.Role.SHOP and d.shop:
		options.append(["Ver a loja", func() -> void:
			shop_window.open_shop(d.shop)
			_show(shop_window)])
	if d.role == NpcData.Role.SMITH and not d.recipes.is_empty():
		options.append(["Forjar algo", func() -> void:
			craft_window.open_recipes(d.recipes, "Forja do Bruno")
			_show(craft_window)])
	options.append(["Tchau", talk_window.close])
	talk_window.talk(d, text, options)
	if _open != talk_window:
		_show(talk_window)


func _offer(npc: Npc, q: QuestData) -> void:
	var t := "%s\n\n[color=#%s]Recompensa: %s[/color]" % [q.offer_text, UiKit.hex(UiKit.GOLD), q.rewards_text()]
	talk_window.talk(npc.data, t, [
		["Aceitar", func() -> void:
			quest_log.accept(q)
			_talk_menu(npc, "Conto com você!")],
		["Agora não", _talk_menu.bind(npc, "Tudo bem, fica para depois.")],
	])


func _turn_in(npc: Npc, q: QuestData) -> void:
	if quest_log.turn_in(q):
		_talk_menu(npc, "%s\n\n[color=#%s]Recebeu: %s[/color]" % [q.done_text, UiKit.hex(UiKit.GOLD), q.rewards_text()])


# --- itens e combate ---

func _item(id: String) -> ItemData:
	return load("res://data/items/%s.tres" % id)


func _drop(s: ItemStack, pos: Vector2) -> void:
	var p := Pickup.make(s, pos)
	add_child(p)


func _on_item_activated(v: SlotView) -> void:
	if v.mode == SlotView.Mode.EQUIPMENT:
		if player.unequip(v.slot):
			Sfx.play("equip")
		else:
			hud.message("Mochila cheia", UiKit.BAD)
		return
	var s := v.stack()
	if s.item.is_equipment():
		player.equip_slot(v.index)
		Sfx.play("equip")
	elif s.item.type == ItemData.Type.CONSUMABLE:
		if not player.use_slot(v.index):
			hud.message("Não teve efeito agora", UiKit.BAD)
	else:
		hud.message("%s não se usa" % s.item.display_name, UiKit.TEXT_DIM)


func _on_enemy_died(e: Enemy) -> void:
	var xp := e.data.xp_for(e.level)
	player.stats.add_xp(xp)
	var gold := e.data.loot.roll_gold() if e.data.loot else 0
	player.wallet.add(gold)
	hud.message("%s Nv %d derrotado: +%d XP, +%d moedas" % [e.data.display_name, e.level, xp, gold], UiKit.GOLD)
	if e.data.loot:
		for s in e.data.loot.roll():
			_drop(s, e.position + Vector2.from_angle(randf() * TAU) * randf_range(10, 30))
	quest_log.notify_kill(e.data.id)
	Sfx.play("death")


func _on_player_died() -> void:
	var lost := int(player.wallet.gold * death_gold_loss)
	player.wallet.spend(lost)
	player.position = home_position
	_update_camera()
	player.status.clear()
	player.stats.full_restore()
	hud.message("Você desmaiou e acordou em casa. Perdeu %d moedas." % lost, UiKit.BAD)


func _debug_give() -> void:
	player.stats.add_xp(player.stats.xp_needed() - player.stats.xp)
	player.wallet.add(200)
	var by_rarity := {}
	for id in DEBUG_EQUIP:
		var it := _item(id)
		by_rarity.get_or_add(it.rarity, []).append(it)
	for r in by_rarity:
		player.inventory.add_item((by_rarity[r] as Array).pick_random())
	player.inventory.add_item(_item("pocao_vida"), 3)
	player.inventory.add_item(_item("pocao_mana"), 2)
	for id in ["minerio", "couro", "presa", "seda", "erva", "gosma"]:
		player.inventory.add_item(_item(id), 3)
	hud.message("Debug: +1 nível, +200 moedas, itens (comum, raro, épico), poções e materiais", Color(1, 0.5, 0.5))
	Sfx.play("level")


func _update_tint() -> void:
	var h := clock.hour_f()
	var day := Color(1, 1, 1)
	var dusk := Color(1.0, 0.8, 0.65)
	var night := Color(0.45, 0.5, 0.75)
	var c := day
	if h >= 17.0 and h < 19.0:
		c = day.lerp(dusk, (h - 17.0) / 2.0)
	elif h >= 19.0 and h < 21.0:
		c = dusk.lerp(night, (h - 19.0) / 2.0)
	elif h >= 21.0 or h < 5.0:
		c = night
	elif h >= 5.0 and h < 7.0:
		c = night.lerp(day, (h - 5.0) / 2.0)
	tint.color = c


## Lê as teclas mesmo com o jogo pausado (janelas abertas).
class KeyRouter:
	extends Node
	var main: Node

	func _unhandled_input(event: InputEvent) -> void:
		if event.is_pressed() and not event.is_echo() and main.handle_key(event):
			get_viewport().set_input_as_handled()
