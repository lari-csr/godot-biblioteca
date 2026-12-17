extends Node
## Sons gerados por código (sem arquivos). Uso: Sfx.play("hit") ou Sfx.play_at("hit", posição) (som 3D).
## Ids: jump, land, step, swing, hit, hurt, die, enemy_alert, enemy_jump, enemy_die, pick, drop, throw, door_open, door_close, lever, button, plate, trap, quake, crate, torch, time, view, pause, menu_move, menu_ok, save.
## Autoload: os componentes não chamam isto; quem chama é a cena do jogo, pelos sinais.

signal played(id: StringName)  ## útil para testes e debug

const RATE := 22050
## id: [[frequência, duração, frequência final (opcional)], ...], onda, volume.
## Frequência 0 = ruído. Ondas: square, triangle, sine.
const SOUNDS := {
	"jump": [[[300, 0.1, 600]], "sine", 0.25],
	"land": [[[0, 0.05]], "sine", 0.25],
	"step": [[[0, 0.03]], "sine", 0.12],
	"swing": [[[0, 0.02], [500, 0.07, 200]], "triangle", 0.22],
	"hit": [[[0, 0.02], [250, 0.07, 90]], "square", 0.25],
	"hurt": [[[500, 0.06, 180], [0, 0.04]], "square", 0.28],
	"die": [[[600, 0.08, 300], [300, 0.3, 60]], "square", 0.3],
	"enemy_alert": [[[440, 0.06], [660, 0.1]], "square", 0.18],
	"enemy_jump": [[[200, 0.12, 450]], "square", 0.15],
	"enemy_die": [[[400, 0.08, 120], [0, 0.08]], "square", 0.25],
	"pick": [[[500, 0.05, 800]], "sine", 0.3],
	"drop": [[[300, 0.06, 150]], "sine", 0.3],
	"throw": [[[0, 0.03], [400, 0.12, 900]], "sine", 0.3],
	"door_open": [[[150, 0.3, 110]], "square", 0.12],
	"door_close": [[[110, 0.2, 80], [0, 0.04]], "square", 0.15],
	"lever": [[[0, 0.02], [600, 0.04], [0, 0.02]], "square", 0.15],
	"button": [[[800, 0.035]], "sine", 0.3],
	"plate": [[[200, 0.06]], "triangle", 0.3],
	"trap": [[[880, 0.08], [660, 0.08], [880, 0.08], [660, 0.08]], "square", 0.15],
	"quake": [[[0, 0.5]], "sine", 0.4],
	"crate": [[[700, 0.05], [900, 0.08]], "triangle", 0.25],
	"torch": [[[0, 0.15]], "sine", 0.18],
	"time": [[[523, 0.06], [659, 0.1]], "sine", 0.25],
	"view": [[[1000, 0.03]], "sine", 0.2],
	"pause": [[[600, 0.06], [400, 0.08]], "sine", 0.25],
	"menu_move": [[[900, 0.03]], "sine", 0.18],
	"menu_ok": [[[700, 0.05], [1050, 0.08]], "triangle", 0.3],
	"save": [[[523, 0.06], [784, 0.06], [1047, 0.12]], "triangle", 0.3],
}

@export var volume_db := -9.0
@export var enabled := true
## Intervalo mínimo entre dois sons iguais (evita estouro com muitos tiros).
@export var min_gap_ms := 45

var _sounds := {}
var _players: Array[AudioStreamPlayer] = []
var _next := 0
var _last := {}
var _players_3d: Array[AudioStreamPlayer3D] = []
var _next_3d := 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for i in 12:
		var p := AudioStreamPlayer.new()
		p.volume_db = volume_db
		add_child(p)
		_players.append(p)
	for i in 8:
		var p3 := AudioStreamPlayer3D.new()
		p3.volume_db = volume_db + 6.0
		p3.unit_size = 6.0
		p3.max_distance = 40.0
		add_child(p3)
		_players_3d.append(p3)
	for id: String in SOUNDS:
		var d: Array = SOUNDS[id]
		_sounds[StringName(id)] = _make(d[0], d[1], d[2])


## random_pitch: variação aleatória (0,1 = ±10%), para não cansar o ouvido.
func play(id: StringName, pitch := 1.0, random_pitch := 0.0) -> void:
	if not _can_play(id):
		return
	var p := _players[_next]
	_next = (_next + 1) % _players.size()
	p.stream = _sounds[id]
	p.pitch_scale = pitch * (1.0 + randf_range(-random_pitch, random_pitch))
	p.play()
	played.emit(id)


func has_sound(id: StringName) -> bool:
	return _sounds.has(id)


## Som com posição no mundo 3D (mais baixo longe da câmera).
func play_at(id: StringName, pos: Vector3, pitch := 1.0, random_pitch := 0.0) -> void:
	if not _can_play(id):
		return
	var p := _players_3d[_next_3d]
	_next_3d = (_next_3d + 1) % _players_3d.size()
	p.global_position = pos
	p.stream = _sounds[id]
	p.pitch_scale = pitch * (1.0 + randf_range(-random_pitch, random_pitch))
	p.play()
	played.emit(id)


func _can_play(id: StringName) -> bool:
	if not enabled or not _sounds.has(id):
		return false
	var now := Time.get_ticks_msec()
	if now - int(_last.get(id, -1000)) < min_gap_ms:
		return false
	_last[id] = now
	return true


func _make(notes: Array, wave: String, amp: float) -> AudioStreamWAV:
	var data := PackedByteArray()
	var ph := 0.0
	for n: Array in notes:
		var f0: float = n[0]
		var f1: float = n[2] if n.size() > 2 else f0
		var count := int(float(n[1]) * RATE)
		for i in count:
			var t := float(i) / count
			ph = fmod(ph + lerpf(f0, f1, t) / RATE, 1.0)
			var v := 0.0
			if f0 <= 0.0:
				v = randf_range(-1.0, 1.0)
			elif wave == "square":
				v = 1.0 if ph < 0.5 else -1.0
			elif wave == "triangle":
				v = 4.0 * absf(ph - 0.5) - 1.0
			else:
				v = sin(ph * TAU)
			var env := minf(1.0, i / (RATE * 0.003)) * (1.0 - t)  # ataque curto, some até o fim
			var s := int(clampf(v * env * amp, -1.0, 1.0) * 32767.0)
			data.append(s & 0xFF)
			data.append((s >> 8) & 0xFF)
	var w := AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = RATE
	w.data = data
	return w
