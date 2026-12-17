extends Node
## Sons gerados por código (sem arquivos). Uso: Sfx.play("hit").
## Ids: jump, double_jump, wall_jump, land, dash, die, respawn, coin, checkpoint, spring, stomp, crumble, toggle, enemy_shot, boss_hit, boss_roar, boss_die, win.
## Autoload: os componentes não chamam isto; quem chama é a cena do jogo, pelos sinais.

signal played(id: StringName)  ## útil para testes e debug

const RATE := 22050
## id: [[frequência, duração, frequência final (opcional)], ...], onda, volume.
## Frequência 0 = ruído. Ondas: square, triangle, sine.
const SOUNDS := {
	"jump": [[[300, 0.12, 650]], "square", 0.14],
	"double_jump": [[[450, 0.12, 950]], "square", 0.14],
	"wall_jump": [[[0, 0.02], [350, 0.1, 700]], "square", 0.14],
	"land": [[[0, 0.05]], "square", 0.18],
	"dash": [[[0, 0.03], [250, 0.1, 1000]], "sine", 0.25],
	"die": [[[600, 0.08, 300], [300, 0.25, 60]], "square", 0.3],
	"respawn": [[[392, 0.06], [523, 0.06], [784, 0.1]], "triangle", 0.35],
	"coin": [[[988, 0.04], [1319, 0.09]], "square", 0.1],
	"checkpoint": [[[523, 0.08], [659, 0.08], [784, 0.08], [1047, 0.2]], "triangle", 0.4],
	"spring": [[[200, 0.18, 900]], "sine", 0.35],
	"stomp": [[[0, 0.02], [400, 0.08, 120]], "square", 0.25],
	"crumble": [[[0, 0.18]], "square", 0.15],
	"toggle": [[[800, 0.035]], "sine", 0.3],
	"enemy_shot": [[[700, 0.07, 250]], "triangle", 0.2],
	"boss_hit": [[[0, 0.03], [200, 0.12, 80]], "square", 0.3],
	"boss_roar": [[[110, 0.35, 70]], "square", 0.25],
	"boss_die": [[[0, 0.1], [300, 0.3, 40], [0, 0.3]], "square", 0.35],
	"win": [[[523, 0.1], [659, 0.1], [784, 0.1], [1047, 0.4]], "triangle", 0.5],
}

@export var volume_db := -9.0
@export var enabled := true
## Intervalo mínimo entre dois sons iguais (evita estouro com muitos tiros).
@export var min_gap_ms := 45

var _sounds := {}
var _players: Array[AudioStreamPlayer] = []
var _next := 0
var _last := {}


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for i in 12:
		var p := AudioStreamPlayer.new()
		p.volume_db = volume_db
		add_child(p)
		_players.append(p)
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
