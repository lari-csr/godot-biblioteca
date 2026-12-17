class_name Ship
extends Node2D
## Nave do jogador: 8 direções sem sair da área, tiro segurando o botão,
## modo foco (lenta, mostra o ponto de colisão), vidas, renascer invencível,
## bombas, raspão, nível de tiro, troca de arma e ajudantes.
## A colisão é um círculo minúsculo (hit_radius), bem menor que o desenho.
## Alvo dos tiros inimigos: grupo "shmup_player" (hit_radius, can_be_hit, take_hit, graze).

signal died(lives_left: int)
signal game_over
signal respawned
signal bomb_used
signal grazed(point: Vector2)
signal collected(item: PowerItemData, weapon: ShipWeapon, was_useful: bool)
## Vidas, bombas, nível, arma ou ajudantes mudaram (para o HUD).
signal changed

@export_group("Movimento")
@export var speed := 165.0
## Velocidade no modo foco.
@export var focus_speed := 65.0
## Área onde a nave pode andar (o Playfield passa).
@export var bounds := Rect2(0, 0, 288, 360)
## Distância mínima da borda.
@export var edge := 8.0

@export_group("Colisão")
## Raio que morre. O desenho tem uns 14 px; a colisão, 2,5.
@export var hit_radius := 2.5
## Tiros que passam dentro deste raio (sem acertar) contam raspão.
@export var graze_radius := 16.0

@export_group("Vidas e bombas")
## Vidas extras (0 = acabou na próxima morte).
@export var lives := 2
@export var max_lives := 6
## Bombas ao começar e ao renascer.
@export var bombs_per_life := 3
@export var max_bombs := 6
@export var respawn_delay := 1.0
## Invencibilidade ao renascer (s).
@export var invincible_time := 2.5
## Invencibilidade durante a bomba (s).
@export var bomb_time := 1.8

@export_group("Armas")
@export var gun: ShipGun
@export var weapon: ShipWeapon
@export_range(1, 3) var level := 1
@export var max_level := 3
@export var wingman_scene: PackedScene
@export var max_wingmen := 2
## Pool dos tiros do jogador (para a arma e os ajudantes).
@export var pool: ShotPool

var bombs := 0
var alive := true
var focused := false
## Debug: tiros e inimigos não matam.
var debug_invincible := false
## Desligue para parar os controles (tela de resultado).
var controls_enabled := true
var wingmen: Array[Wingman] = []
var invincible_left := 0.0
var bomb_left := 0.0
var start_position := Vector2.ZERO

var _respawn_left := 0.0
var _t := 0.0


func _ready() -> void:
	bombs = bombs_per_life
	start_position = position
	if gun and pool:
		gun.pool = pool
	_sync_gun()


func _physics_process(delta: float) -> void:
	_t += delta
	invincible_left = maxf(invincible_left - delta, 0.0)
	bomb_left = maxf(bomb_left - delta, 0.0)
	if not alive:
		_respawn_left -= delta
		if _respawn_left <= 0.0 and lives >= 0:
			_respawn()
		return
	focused = controls_enabled and Input.is_action_pressed("focus")
	var input := Input.get_vector("move_left", "move_right", "move_up", "move_down") if controls_enabled else Vector2.ZERO
	# O controle é da tela; o jogo pode estar girado (rolagem horizontal).
	var dir := input.rotated(-global_rotation)
	position += dir * (focus_speed if focused else speed) * delta
	var area := bounds.grow(-edge)
	position = position.clamp(area.position, area.end)
	var shooting := controls_enabled and Input.is_action_pressed("shoot")
	gun.firing = shooting
	gun.focused = focused
	for w in wingmen:
		w.gun.firing = shooting
		w.focused = focused
	if controls_enabled and Input.is_action_just_pressed("bomb"):
		use_bomb()
	# Pisca enquanto está invencível.
	modulate.a = 0.35 if is_invincible() and int(_t * 15.0) % 2 == 0 else 1.0
	queue_redraw()


func is_invincible() -> bool:
	return invincible_left > 0.0 or bomb_left > 0.0


func use_bomb() -> bool:
	if bombs <= 0 or not alive or bomb_left > 0.0:
		return false
	bombs -= 1
	bomb_left = bomb_time
	bomb_used.emit()
	changed.emit()
	return true


func can_be_hit() -> bool:
	return alive and not is_invincible()


func take_hit(_damage: int, _point: Vector2) -> void:
	if not can_be_hit() or debug_invincible:
		return
	alive = false
	visible = false
	gun.firing = false
	for w in wingmen:
		w.gun.firing = false
	lives -= 1
	# Perde força ao morrer: um nível de tiro e um ajudante.
	level = maxi(1, level - 1)
	if not wingmen.is_empty():
		wingmen.pop_back().queue_free()
	_sync_gun()
	_respawn_left = respawn_delay
	died.emit(lives)
	changed.emit()
	if lives < 0:
		controls_enabled = false
		game_over.emit()


func graze(point: Vector2) -> void:
	if alive:
		grazed.emit(point)


func can_collect() -> bool:
	return alive


## Pega um item. Devolve false se não serviu (nível já no máximo...): a fase dá pontos.
func collect(item: PowerItemData, new_weapon: ShipWeapon = null) -> bool:
	var useful := true
	match item.kind:
		PowerItemData.Kind.POWER:
			useful = level < max_level
			level = mini(level + 1, max_level)
		PowerItemData.Kind.WEAPON:
			useful = new_weapon != null and new_weapon != weapon
			if new_weapon:
				weapon = new_weapon
		PowerItemData.Kind.BOMB:
			useful = bombs < max_bombs
			bombs = mini(bombs + 1, max_bombs)
		PowerItemData.Kind.WINGMAN:
			useful = add_wingman()
		PowerItemData.Kind.LIFE:
			useful = lives < max_lives
			lives = mini(lives + 1, max_lives)
		PowerItemData.Kind.POINTS:
			useful = false
	_sync_gun()
	collected.emit(item, new_weapon, useful)
	changed.emit()
	return useful


func add_wingman() -> bool:
	if wingman_scene == null or wingmen.size() >= max_wingmen:
		return false
	var w := wingman_scene.instantiate() as Wingman
	var side := -1.0 if wingmen.size() % 2 == 0 else 1.0
	w.leader = self
	w.offset = Vector2(22 * side, 6)
	w.focus_offset = Vector2(10 * side, -14)
	w.position = position
	w.gun.pool = pool
	get_parent().add_child(w)
	wingmen.append(w)
	changed.emit()
	return true


func _respawn() -> void:
	alive = true
	visible = true
	controls_enabled = true
	position = start_position
	invincible_left = invincible_time
	bombs = maxi(bombs, bombs_per_life)
	respawned.emit()
	changed.emit()


func _sync_gun() -> void:
	if gun:
		gun.weapon = weapon
		gun.level = level


func _draw() -> void:
	# Chama do motor (desenhada sobre o corpo, na cauda).
	var f := 4.0 + sin(_t * 50.0) * 1.5
	draw_colored_polygon(PackedVector2Array([Vector2(-3, 7), Vector2(3, 7), Vector2(0, 7 + f)]), Color(1, 0.7, 0.3, 0.9))
	if focused or debug_invincible:
		# Ponto de colisão (e o raio do raspão).
		draw_arc(Vector2.ZERO, graze_radius, 0, TAU, 32, Color(1, 1, 1, 0.18), 1.0)
		draw_circle(Vector2.ZERO, hit_radius + 1.5, Color(1, 0.15, 0.25))
		draw_circle(Vector2.ZERO, hit_radius, Color.WHITE)
