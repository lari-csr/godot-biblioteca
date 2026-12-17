extends SceneTree
# Gera res://level/test_level.tscn: pinta o TileMapLayer e posiciona os objetos, área por área.
# godot --headless --path . -s res://tools/build_level.gd
# Atenção: sobrescreve a cena. Se editar a fase no editor, não rode de novo (ou mude aqui).

const T := 32
const GROUND := 20 # linha da superfície do chão
const BOTTOM := 24 # última linha

const GRASS := Vector2i(0, 0)
const DIRT := Vector2i(1, 0)
const PLANK := Vector2i(2, 0)
const STONE := Vector2i(3, 0)

var PlayerScene: PackedScene = load("res://player/player.tscn")
var HudScene: PackedScene = load("res://level/hud.tscn")
var CoinScene: PackedScene = load("res://coin/coin.tscn")
var CheckpointScene: PackedScene = load("res://checkpoint/checkpoint.tscn")
var SpikesScene: PackedScene = load("res://spikes/spikes.tscn")
var SpringScene: PackedScene = load("res://spring/spring.tscn")
var LadderScene: PackedScene = load("res://ladder/ladder.tscn")
var MovingScene: PackedScene = load("res://moving_platform/moving_platform.tscn")
var FallingScene: PackedScene = load("res://falling_platform/falling_platform.tscn")
var EnemyScene: PackedScene = load("res://enemy_walker/enemy_walker.tscn")
var ShooterScene: PackedScene = load("res://enemy_shooter/enemy_shooter.tscn")
var BossScene: PackedScene = load("res://boss/boss.tscn")
var player: Player

var cells := {} # Vector2i -> "dirt" | "stone" | "plank"
var level: Node2D
var title_settings := LabelSettings.new()
var text_settings := LabelSettings.new()
var folders := {}


# _initialize roda depois dos autoloads (a fase usa o Sfx).
func _initialize() -> void:
	level = Node2D.new()
	level.name = "Level"
	level.set_script(load("res://level/level.gd"))

	var sky := CanvasLayer.new()
	sky.name = "Sky"
	sky.layer = -10
	add(level, sky)
	var sky_rect := ColorRect.new()
	sky_rect.name = "Color"
	sky_rect.color = Color(0.13, 0.16, 0.26)
	sky_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	sky_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add(sky, sky_rect)

	var tiles := TileMapLayer.new()
	tiles.name = "Tiles"
	tiles.tile_set = load("res://tiles/tileset.tres")
	add(level, tiles)

	for f: String in ["Labels", "Platforms", "Objects", "Hazards", "Coins", "Checkpoints", "Enemies"]:
		var n := Node2D.new()
		n.name = f
		add(level, n)
		folders[f] = n

	title_settings.font_size = 28
	title_settings.outline_size = 8
	title_settings.outline_color = Color(0, 0, 0)
	title_settings.font_color = Color(1, 0.95, 0.7)
	text_settings.font_size = 16
	text_settings.outline_size = 5
	text_settings.outline_color = Color(0, 0, 0)

	player = PlayerScene.instantiate()
	player.position = Vector2(3 * T + 16, GROUND * T)
	build_areas()

	# Pinta os tiles: terra com espaço vazio em cima vira grama.
	for c: Vector2i in cells:
		var kind: String = cells[c]
		var atlas := DIRT
		if kind == "stone":
			atlas = STONE
		elif kind == "plank":
			atlas = PLANK
		elif cells.get(c + Vector2i.UP, "") not in ["dirt", "stone"]:
			atlas = GRASS
		tiles.set_cell(c, 0, atlas)

	add(level, player)
	var cam := Camera2D.new()
	cam.name = "Camera"
	cam.set_script(load("res://camera/look_ahead_camera.gd"))
	cam.position_smoothing_enabled = true
	cam.position_smoothing_speed = 7.0
	add(level, cam)
	cam.set("target", player)
	cam.set("limits_from", tiles)
	var hud: CanvasLayer = HudScene.instantiate()
	add(level, hud)

	level.set("player", player)
	level.set("camera", cam)
	level.set("hud", hud)
	level.set("tiles", tiles)

	var packed := PackedScene.new()
	var err := packed.pack(level)
	if err == OK:
		err = ResourceSaver.save(packed, "res://level/test_level.tscn")
	print("fase salva: ", error_string(err))
	level.free()
	quit()


# --- Áreas da fase (cada função recebe a coluna inicial e devolve a largura) ---

func build_areas() -> void:
	solid(-2, 0, -1, BOTTOM, "stone") # parede da esquerda
	var x := 0
	for area: Callable in [area_run, area_coyote, area_double_jump, area_wall, area_dash,
			area_one_way, area_ladder, area_moving, area_falling, area_spring,
			area_spikes, area_coins, area_enemy, area_shooter, area_boss, area_end]:
		x += area.call(x)
	solid(x, 0, x + 1, BOTTOM, "stone") # parede da direita


func area_run(a: int) -> int:
	label(a + 6, "1. Correr e pular",
		"Aceleração e desaceleração: solte a direção e ele freia aos poucos.\nSegure o pulo para ir alto; solte cedo para um pulo baixo.")
	ground(a, a + 33)
	solid(a + 11, 19, a + 13, 19)
	solid(a + 18, 18, a + 20, 19)
	solid(a + 25, 17, a + 27, 19)
	coins_row(a + 11, a + 13, 17)
	coins_row(a + 18, a + 20, 16)
	coins_row(a + 25, a + 27, 15)
	return 34


func area_coyote(a: int) -> int:
	label(a + 1, "2. Coyote time e jump buffer",
		"Dá para pular um instante depois de sair da beirada.\nApertar o pulo um pouco antes de pousar também vale.\nO segundo buraco é mais largo: pule bem na beirada.")
	checkpoint(a + 1)
	ground(a, a + 7)
	pit(a + 8, a + 12)
	ground(a + 13, a + 17)
	pit(a + 18, a + 23)
	ground(a + 24, a + 29)
	coin(a + 10, 17)
	coin(a + 21, 17)
	return 30


func area_double_jump(a: int) -> int:
	label(a + 1, "3. Pulo duplo", "Aperte o pulo de novo no ar.\nO bloco é alto demais para um pulo só.")
	checkpoint(a + 1)
	ground(a, a + 23)
	solid(a + 10, 15, a + 13, 19)
	coins_row(a + 10, a + 13, 13)
	return 24


func area_wall(a: int) -> int:
	label(a + 1, "4. Deslizar e pular na parede",
		"Caindo encostado na parede (segurando na direção dela), desliza devagar.\nPule para ir para o outro lado. Suba até as moedas lá em cima.")
	checkpoint(a + 1)
	ground(a, a + 29)
	solid(a + 9, 4, a + 10, 16, "stone")
	solid(a + 15, 4, a + 16, 16, "stone")
	coins_row(a + 9, a + 16, 2)
	coin(a + 12, 9)
	coin(a + 13, 9)
	return 30


func area_dash(a: int) -> int:
	label(a + 1, "5. Dash",
		"Shift (ou J/X): dash nas 8 direções. Recarrega ao tocar o chão.\nO teto baixo não deixa usar o pulo duplo: pule e dê o dash no ar.")
	checkpoint(a + 1)
	ground(a, a + 8)
	pit(a + 9, a + 18)
	solid(a + 9, 13, a + 18, 14, "stone")
	ground(a + 19, a + 29)
	coins_row(a + 12, a + 15, 17)
	return 30


func area_one_way(a: int) -> int:
	label(a + 1, "6. Plataformas vazadas", "Atravesse pulando por baixo.\nEm cima, aperte para baixo (S ou ↓) para descer.")
	checkpoint(a + 1)
	ground(a, a + 25)
	one_way(a + 5, a + 9, 17)
	one_way(a + 9, a + 13, 14)
	one_way(a + 13, a + 17, 11)
	coins_row(a + 14, a + 16, 9)
	return 26


func area_ladder(a: int) -> int:
	label(a + 1, "7. Escada", "Para cima ou para baixo (W/S ou ↑/↓) para subir e descer.\nPule para soltar da escada.")
	checkpoint(a + 1)
	ground(a, a + 25)
	solid(a + 11, 10, a + 22, 19)
	one_way(a + 9, a + 10, 10)
	ladder(a + 10, 10, 19)
	coins_row(a + 14, a + 20, 8)
	return 26


func area_moving(a: int) -> int:
	label(a + 1, "8. Plataformas móveis", "Suba nelas: o jogador vai junto.")
	checkpoint(a + 1)
	ground(a, a + 5)
	pit(a + 6, a + 18)
	moving(a + 7, 18, 3, Vector2(8, 0), 2.5)
	solid(a + 19, 18, a + 20, BOTTOM)
	pit(a + 21, a + 25)
	moving(a + 22, 18, 3, Vector2(0, -7), 2.5)
	solid(a + 26, 12, a + 33, BOTTOM)
	coins_row(a + 11, a + 13, 15)
	coins_row(a + 28, a + 31, 10)
	return 34


func area_falling(a: int) -> int:
	label(a + 1, "9. Plataformas que caem", "Tremem quando você pisa, caem\ne voltam depois de alguns segundos.")
	checkpoint(a + 1)
	ground(a, a + 4)
	pit(a + 5, a + 26)
	for p: Vector2i in [Vector2i(6, 19), Vector2i(10, 18), Vector2i(14, 18), Vector2i(18, 19), Vector2i(22, 19)]:
		falling(a + p.x, p.y, 2)
		coin(a + p.x, p.y - 2)
	ground(a + 27, a + 31)
	return 32


func area_spring(a: int) -> int:
	label(a + 1, "10. Mola", "Pise na mola para ser jogado para cima.")
	checkpoint(a + 1)
	ground(a, a + 21)
	spring(a + 7)
	one_way(a + 6, a + 11, 8)
	coins_row(a + 7, a + 10, 6)
	return 22


func area_spikes(a: int) -> int:
	label(a + 1, "11. Espinhos e checkpoint",
		"Encostou no espinho, volta à última bandeira (cada área tem uma).\nR também volta na hora.")
	checkpoint(a + 1)
	ground(a, a + 29)
	spikes(a + 8, a + 9, GROUND)
	spikes(a + 14, a + 16, GROUND)
	solid(a + 21, 19, a + 21, 19)
	spikes(a + 22, a + 24, GROUND)
	coin(a + 15, 16)
	coin(a + 23, 16)
	return 30


func area_coins(a: int) -> int:
	label(a + 1, "12. Moedas", "Pegue todas! O contador fica no canto da tela.")
	checkpoint(a + 1)
	ground(a, a + 25)
	for i in 3:
		var x0 := a + 5 + i * 7
		for j in 5:
			var h: int = [0, 2, 3, 2, 0][j]
			coin(x0 + j, 18 - h)
	return 26


func area_enemy(a: int) -> int:
	label(a + 1, "13. Inimigo",
		"Anda e vira na parede ou na beirada.\nPule em cima para derrotar (segure o pulo para quicar mais alto).\nEncostar de lado mata.")
	checkpoint(a + 1)
	ground(a, a + 33)
	solid(a + 4, 18, a + 4, 19)
	solid(a + 15, 18, a + 15, 19)
	enemy(a + 10, GROUND)
	solid(a + 19, 17, a + 27, 17)
	enemy(a + 23, 17)
	solid(a + 33, 18, a + 33, 19)
	enemy(a + 30, GROUND)
	coins_row(a + 21, a + 25, 15)
	return 34


func area_shooter(a: int) -> int:
	label(a + 1, "14. Inimigo que atira",
		"Pisca e atira quando vê você. Paredes bloqueiam os tiros.\nPule em cima para derrotar.")
	checkpoint(a + 1)
	ground(a, a + 30)
	solid(a + 8, 18, a + 8, 19)  # cobertura
	shooter(a + 14, GROUND, false)
	solid(a + 20, 16, a + 20, 19)  # pilar fino: lá de cima ele vê o chão
	shooter(a + 20, 16, true)  # este mira direto
	solid(a + 26, 18, a + 26, 19)
	shooter(a + 29, GROUND, false)
	return 31


func area_boss(a: int) -> int:
	label(a + 1, "15. Chefe",
		"Pise na cabeça 6 vezes. Ele treme antes de atacar.\nFase 2: tiros em leque. Fase 3: mais rápido e ondas no chão.")
	checkpoint(a + 1)
	ground(a, a + 36)
	solid(a + 6, 18, a + 6, 19)
	solid(a + 35, 14, a + 36, 19, "stone")
	one_way(a + 11, a + 14, 16)
	one_way(a + 25, a + 28, 16)
	var b: Node2D = BossScene.instantiate()
	b.position = Vector2((a + 26) * T, GROUND * T)
	add(folders["Enemies"], b)
	b.set("target", player)
	return 37


func area_end(a: int) -> int:
	label(a + 1, "Fim da fase de teste!", "Volte e teste com as habilidades desligadas (teclas 1 a 0).")
	checkpoint(a + 1)
	ground(a, a + 13)
	return 14


# --- Ajudantes ---

func add(parent: Node, node: Node) -> void:
	parent.add_child(node, true)
	node.owner = level


func solid(x0: int, y0: int, x1: int, y1: int, kind := "dirt") -> void:
	for x in range(x0, x1 + 1):
		for y in range(y0, y1 + 1):
			cells[Vector2i(x, y)] = kind


func ground(x0: int, x1: int, top := GROUND) -> void:
	solid(x0, top, x1, BOTTOM)


## Buraco com chão lá embaixo coberto de espinhos.
func pit(x0: int, x1: int) -> void:
	solid(x0, BOTTOM - 1, x1, BOTTOM)
	spikes(x0, x1, BOTTOM - 1)


func one_way(x0: int, x1: int, row: int) -> void:
	for x in range(x0, x1 + 1):
		cells[Vector2i(x, row)] = "plank"


func label(x: int, title: String, text: String) -> void:
	var box := VBoxContainer.new()
	box.name = "Area"
	box.position = Vector2(x * T, 4 * T)
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add(folders["Labels"], box)
	var t := Label.new()
	t.name = "Title"
	t.text = title
	t.label_settings = title_settings
	add(box, t)
	var s := Label.new()
	s.name = "Text"
	s.text = text
	s.label_settings = text_settings
	add(box, s)


func coin(x: int, y: int) -> void:
	var c: Node2D = CoinScene.instantiate()
	c.position = Vector2(x * T + 16, y * T + 16)
	add(folders["Coins"], c)


func coins_row(x0: int, x1: int, y: int) -> void:
	for x in range(x0, x1 + 1):
		coin(x, y)


func checkpoint(x: int, surface := GROUND) -> void:
	var c: Node2D = CheckpointScene.instantiate()
	c.position = Vector2(x * T + 16, surface * T)
	add(folders["Checkpoints"], c)


func spikes(x0: int, x1: int, surface: int) -> void:
	var s: Node2D = SpikesScene.instantiate()
	s.position = Vector2(x0 * T, surface * T)
	s.set("width", float((x1 - x0 + 1) * T))
	add(folders["Hazards"], s)


func spring(x: int, surface := GROUND) -> void:
	var s: Node2D = SpringScene.instantiate()
	s.position = Vector2(x * T + 16, surface * T)
	add(folders["Objects"], s)


func ladder(x: int, top_row: int, bottom_row: int) -> void:
	var l: Node2D = LadderScene.instantiate()
	l.position = Vector2(x * T + 16, top_row * T)
	l.set("height", float((bottom_row - top_row + 1) * T))
	add(folders["Objects"], l)


func moving(x: int, row: int, w: int, travel: Vector2, duration: float) -> void:
	var p: Node2D = MovingScene.instantiate()
	p.position = Vector2(x * T, row * T)
	p.set("size", Vector2(w * T, 16))
	p.set("travel", travel * T)
	p.set("duration", duration)
	add(folders["Platforms"], p)


func falling(x: int, row: int, w: int) -> void:
	var p: Node2D = FallingScene.instantiate()
	p.position = Vector2(x * T, row * T)
	p.set("size", Vector2(w * T, 16))
	add(folders["Platforms"], p)


func enemy(x: int, surface: int) -> void:
	var e: Node2D = EnemyScene.instantiate()
	e.position = Vector2(x * T + 16, surface * T)
	add(folders["Enemies"], e)


func shooter(x: int, surface: int, aimed: bool) -> void:
	var e: Node2D = ShooterScene.instantiate()
	e.position = Vector2(x * T + 16, surface * T)
	add(folders["Enemies"], e)
	e.set("target", player)
	e.set("aim_at_target", aimed)
