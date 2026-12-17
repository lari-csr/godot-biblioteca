extends Node2D
## Fase de teste: troca de sala pela borda, iluminação por sala, hit stop,
## tremor, HUD e as teclas de 1 a 0 que ligam e desligam cada coisa.
## Também liga chefe, aliado, furtividade no escuro e o retorno ao menu (Esc).

## Entrou numa sala (a masmorra usa para trancar portas).
signal room_entered(room: Room)

@export_group("Iluminação")
@export var lighting_enabled: bool = true
@export var shadows_enabled: bool = true
@export var dark_color: Color = Color(0.1, 0.09, 0.18)

@export_group("Sensação")
@export var hit_stop_time: float = 0.07
@export var hurt_stop_time: float = 0.12
@export var shake_on_hit: float = 2.0
@export var shake_on_hurt: float = 4.0

@export_group("Troca de sala")
## Quanto o jogador anda para dentro da sala nova.
@export var enter_push: float = 14.0

@export_group("Menu")
## Cena aberta com Esc (vazio = não faz nada).
@export_file("*.tscn") var menu_scene: String = "res://menu/menu.tscn"

const TOGGLES: Array[String] = ["Ataque", "Esquiva", "Interagir", "Direção", "Levar dano",
	"Iluminação", "Sombras", "Hit stop", "Pisca branco", "Tremor"]

var _room: Room
var _rooms: Array[Room] = []
var _changing: bool = false
var _flash_on: bool = true
# Para saber se moeda/chave/vida subiu ou desceu.
var _last_coins: int = 0
var _last_keys: int = 0
var _last_hp: int = 0

@onready var player: Player = $World/Player
@onready var camera: RoomCamera = $RoomCamera
@onready var hud: Hud = $HUD
@onready var canvas_modulate: CanvasModulate = $CanvasModulate
@onready var hit_stop: HitStop = $HitStop


func _ready() -> void:
	_collect_rooms()
	_hook_actors()
	player.combo_hit.connect(_on_combo_hit)
	player.blocked.connect(func() -> void: _float_on_player("Bloqueou", Color(0.6, 0.85, 1)))
	player.parried.connect(_on_parried)
	player.action_failed.connect(func(why: String) -> void: _float_on_player(why, Color(1, 0.6, 0.5)))
	hud.bind_player(player)
	player.health_changed.connect(hud.set_health)
	player.inventory_changed.connect(hud.set_inventory)
	player.hit_landed.connect(_on_hit_landed)
	player.hurt.connect(_on_player_hurt)
	player.died.connect(_on_player_died)
	hud.set_health(player.health.current, player.health.max_health)
	hud.set_inventory(player.coins, player.keys)
	_connect_player_sounds()
	_room = _room_at(player.global_position)
	camera.snap_to_room(_room.rect())
	hud.set_room(_room.title)
	_apply_lighting(true)
	_refresh_toggles()
	room_entered.emit(_room)


func _collect_rooms() -> void:
	_rooms.clear()
	for r in $Rooms.get_children():
		_rooms.append(r as Room)


## Liga quem está na fase: território dos inimigos e chefes.
## A masmorra chama de novo ao gerar outra.
func _hook_actors() -> void:
	# Cada inimigo fica na sala onde começa.
	for e in get_tree().get_nodes_in_group("enemies"):
		var home := _room_at((e as Node2D).global_position)
		if home:
			e.set("territory", home.rect())
	for b in get_tree().get_nodes_in_group("bosses"):
		if not b.is_connected("activated", _on_boss_activated):
			b.connect("activated", _on_boss_activated.bind(b))
			b.connect("slammed", func() -> void: camera.shake(shake_on_hurt * 1.5))
			b.connect("phase_changed", func(_p: int) -> void: camera.shake(shake_on_hurt))
			b.connect("died", _on_boss_died)
	_connect_sounds()


func _physics_process(_delta: float) -> void:
	if _changing:
		return
	var p := player.global_position
	if _room and _room.rect().has_point(p):
		return
	var next := _room_at(p)
	if next and next != _room:
		_change_room(next)


func _room_at(p: Vector2) -> Room:
	for r in _rooms:
		if r.rect().has_point(p):
			return r
	return null


## Pausa, desliza a câmera, empurra o jogador para dentro e volta.
func _change_room(next: Room) -> void:
	_changing = true
	var old := _room.rect()
	var p := player.global_position
	var dir := Vector2.ZERO
	if p.x >= old.end.x:
		dir = Vector2.RIGHT
	elif p.x < old.position.x:
		dir = Vector2.LEFT
	elif p.y >= old.end.y:
		dir = Vector2.DOWN
	else:
		dir = Vector2.UP
	_room = next
	var target := p + dir * enter_push
	get_tree().paused = true
	var tw := create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tw.tween_property(player, "global_position", target, camera.transition_time)
	camera.move_to_room(next.rect(), target)
	hud.set_room(next.title)
	_apply_lighting(false)
	await tw.finished
	player.respawn_point = target
	get_tree().paused = false
	_changing = false
	# Aliado recrutado e perto entra junto; longe, vem andando.
	for a in get_tree().get_nodes_in_group("allies"):
		if a.has_method("is_recruited") and a.is_recruited():
			a.enter_room_with_player(p)
	room_entered.emit(_room)
	Sfx.play(&"room")


# --- Som (só a fase chama o Sfx; os objetos só emitem sinais) ---

func _connect_player_sounds() -> void:
	_last_coins = player.coins
	_last_keys = player.keys
	_last_hp = player.health.current
	player.state_changed.connect(_on_player_state)
	player.combo_hit.connect(func(step: int) -> void: Sfx.play(&"combo" if step == 2 else &"swing", 1.0 + step * 0.1, 0.05))
	player.hit_landed.connect(func() -> void: Sfx.play(&"hit", 1.0, 0.15))
	player.hurt.connect(func() -> void: Sfx.play(&"hurt"))
	player.died.connect(func() -> void: Sfx.play(&"die"))
	player.blocked.connect(func() -> void: Sfx.play(&"block"))
	player.parried.connect(func(_by: Node2D) -> void: Sfx.play(&"parry"))
	player.action_failed.connect(func(_why: String) -> void: Sfx.play(&"fail"))
	player.inventory_changed.connect(_on_inventory_sound)
	player.health_changed.connect(_on_health_sound)
	player.skills.used.connect(func(_i: int, _s: SkillData) -> void: Sfx.play(&"skill"))
	player.status.applied.connect(func(_e: StatusEffectData) -> void: Sfx.play(&"status"))


func _on_player_state(state_name: String) -> void:
	if state_name == "esquivando":
		Sfx.play(&"dodge")


func _on_inventory_sound(coins: int, keys: int) -> void:
	if coins > _last_coins:
		Sfx.play(&"coin", 1.0, 0.05)
	if keys > _last_keys:
		Sfx.play(&"key")
	elif keys < _last_keys:
		Sfx.play(&"unlock")
	_last_coins = coins
	_last_keys = keys


func _on_health_sound(current: int, _maximum: int) -> void:
	if current > _last_hp:
		Sfx.play(&"heal")
	_last_hp = current


## Liga os objetos da fase pelo tipo. Marca quem já ligou (a masmorra chama de novo).
func _connect_sounds() -> void:
	for n in find_children("*", "", true, false):
		if n.has_meta(&"sfx_on"):
			continue
		n.set_meta(&"sfx_on", true)
		if n is Enemy:
			n.died.connect(func() -> void: Sfx.play(&"enemy_die", 1.0, 0.1))
			n.backstabbed.connect(func() -> void: Sfx.play(&"backstab"))
		elif n is Awareness:
			n.state_changed.connect(_on_awareness_sound)
		elif n is Boss:
			n.activated.connect(func() -> void: Sfx.play(&"boss_roar"))
			n.slammed.connect(func() -> void: Sfx.play(&"boss_slam"))
			n.phase_changed.connect(func(_p: int) -> void: Sfx.play(&"boss_phase"))
			n.health_changed.connect(func(_c: int, _m: int) -> void: Sfx.play(&"boss_hit"))
			n.died.connect(func() -> void: Sfx.play(&"boss_die"))
		elif n is Ally:
			n.recruited.connect(func() -> void: Sfx.play(&"ally"))
			n.knocked_out.connect(func() -> void: Sfx.play(&"ally_down"))
		elif n is Chest:
			n.opened.connect(func(_item: ItemData) -> void: Sfx.play(&"chest"))
		elif n is Door:
			n.opened.connect(func() -> void: Sfx.play(&"door"))
		elif n is Breakable:
			n.broken.connect(func() -> void: Sfx.play(&"break", 1.0, 0.15))
		elif n is FloorButton:
			n.pressed_changed.connect(func(on: bool) -> void: Sfx.play(&"button", 1.0 if on else 0.8))
		elif n is Crate:
			n.moved.connect(func() -> void: Sfx.play(&"push", 1.0, 0.1))
	if has_signal(&"room_cleared") and not is_connected(&"room_cleared", _on_room_cleared_sound):
		connect(&"room_cleared", _on_room_cleared_sound)


func _on_awareness_sound(state: int) -> void:
	match state:
		Awareness.State.SUSPICIOUS: Sfx.play(&"suspicious")
		Awareness.State.ALERT: Sfx.play(&"alert")


func _on_room_cleared_sound(_cell: Vector2i) -> void:
	Sfx.play(&"room_clear")


# --- Iluminação ---

func _apply_lighting(instant: bool) -> void:
	var dark := lighting_enabled and _room != null and _room.dark
	var color := dark_color if dark else Color.WHITE
	if instant:
		canvas_modulate.color = color
	else:
		create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS) \
			.tween_property(canvas_modulate, "color", color, camera.transition_time)
	player.light_on = dark
	for light in find_children("*", "PointLight2D", true, false):
		var l := light as PointLight2D
		l.shadow_enabled = shadows_enabled
		if l.get_parent() != player:
			l.enabled = lighting_enabled
	# No escuro o inimigo enxerga menos (perto de tochas enxerga normal).
	for n in get_tree().get_nodes_in_group("awareness"):
		var aw := n as Awareness
		var home := _room_at(aw.global_position)
		aw.darkness = 1.0 if lighting_enabled and home != null and home.dark else 0.0


# --- Sensação ---

func _on_hit_landed() -> void:
	hit_stop.stop(hit_stop_time)
	camera.shake(shake_on_hit)


func _on_player_hurt() -> void:
	hit_stop.stop(hurt_stop_time)
	camera.shake(shake_on_hurt)


func _float_on_player(text: String, col: Color) -> void:
	FloatText.spawn(player.get_parent(), player.global_position + Vector2(0, -30), text, col)


func _on_combo_hit(step: int) -> void:
	if step == 2:
		_float_on_player("Combo!", Color(1, 0.8, 0.4))


func _on_parried(_by: Node2D) -> void:
	_float_on_player("Parry!", Color(1, 1, 0.5))
	hit_stop.stop(hurt_stop_time)
	camera.shake(shake_on_hit)


func _on_boss_activated(boss: Node) -> void:
	hud.show_boss(boss)
	hud.flash_message(str(boss.get("display_name")) + " acordou!")


func _on_boss_died() -> void:
	hud.hide_boss()
	hud.flash_message("Chefe derrotado!", 2.0)


func _on_player_died() -> void:
	hud.flash_message("Você caiu! Voltando ao começo da sala.")
	await get_tree().create_timer(0.4).timeout
	player.respawn()


# --- Liga e desliga (teclas 1 a 0) ---

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("menu") and menu_scene != "" and ResourceLoader.exists(menu_scene):
		get_tree().paused = false
		get_tree().change_scene_to_file.call_deferred(menu_scene)
		return
	var key := event as InputEventKey
	if not key or not key.pressed or key.echo:
		return
	var i := -1
	if key.keycode >= KEY_1 and key.keycode <= KEY_9:
		i = key.keycode - KEY_1
	elif key.keycode == KEY_0:
		i = 9
	if i >= 0:
		_toggle(i)
		get_viewport().set_input_as_handled()


func _toggle(i: int) -> void:
	match i:
		0: player.can_attack = not player.can_attack
		1: player.can_dodge = not player.can_dodge
		2: player.can_interact = not player.can_interact
		3: player.show_facing = not player.show_facing
		4: player.can_take_damage = not player.can_take_damage
		5:
			lighting_enabled = not lighting_enabled
			_apply_lighting(true)
		6:
			shadows_enabled = not shadows_enabled
			_apply_lighting(true)
		7: hit_stop.enabled = not hit_stop.enabled
		8:
			_flash_on = not _flash_on
			for f in get_tree().get_nodes_in_group("hit_flash"):
				(f as HitFlash).enabled = _flash_on
		9: camera.shake_enabled = not camera.shake_enabled
	_refresh_toggles()


func _toggle_value(i: int) -> bool:
	match i:
		0: return player.can_attack
		1: return player.can_dodge
		2: return player.can_interact
		3: return player.show_facing
		4: return player.can_take_damage
		5: return lighting_enabled
		6: return shadows_enabled
		7: return hit_stop.enabled
		8: return _flash_on
		_: return camera.shake_enabled


func _refresh_toggles() -> void:
	var lines := PackedStringArray()
	for i in TOGGLES.size():
		lines.append("%d %s: %s" % [(i + 1) % 10, TOGGLES[i], "sim" if _toggle_value(i) else "não"])
	hud.set_toggles("\n".join(lines))
