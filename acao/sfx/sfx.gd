extends Node
## Sons gerados por código (sem arquivos). Uso: Sfx.play("hit").
## Ids: shoot, shot_heavy, shot_pierce, enemy_shot, hit, kill, explode, hurt, die, coin, powerup, heal, dash, reload, reload_done, switch, countdown, wave, wave_clear, upgrade, game_over.
## Autoload: os componentes não chamam isto; quem chama é a cena do jogo, pelos sinais.

signal played(id: StringName)  ## útil para testes e debug

const RATE := 22050
## id: [[frequência, duração, frequência final (opcional)], ...], onda, volume.
## Frequência 0 = ruído. Ondas: square, triangle, sine.
const SOUNDS := {
	"shoot": [[[0, 0.012], [900, 0.04, 300]], "square", 0.12],
	"shot_heavy": [[[0, 0.09], [120, 0.07, 50]], "square", 0.3],
	"shot_pierce": [[[1400, 0.09, 300]], "sine", 0.28],
	"enemy_shot": [[[600, 0.06, 250]], "triangle", 0.18],
	"hit": [[[0, 0.02], [320, 0.03, 150]], "square", 0.14],
	"kill": [[[520, 0.05, 110], [0, 0.07]], "square", 0.2],
	"explode": [[[0, 0.08], [90, 0.3, 30]], "square", 0.35],
	"hurt": [[[240, 0.07, 100], [0, 0.05]], "square", 0.3],
	"die": [[[440, 0.15, 110], [110, 0.35, 45]], "triangle", 0.45],
	"coin": [[[1319, 0.03], [1760, 0.07]], "square", 0.1],
	"powerup": [[[523, 0.05], [784, 0.05], [1047, 0.12]], "triangle", 0.35],
	"heal": [[[660, 0.06], [880, 0.12]], "sine", 0.35],
	"dash": [[[200, 0.09, 900]], "sine", 0.22],
	"reload": [[[0, 0.02], [420, 0.03], [0, 0.02]], "square", 0.14],
	"reload_done": [[[700, 0.03], [1050, 0.05]], "square", 0.12],
	"switch": [[[800, 0.035]], "sine", 0.3],
	"countdown": [[[660, 0.09]], "sine", 0.3],
	"wave": [[[392, 0.1], [523, 0.1], [659, 0.2]], "triangle", 0.45],
	"wave_clear": [[[523, 0.1], [659, 0.1], [784, 0.1], [1047, 0.3]], "triangle", 0.45],
	"upgrade": [[[523, 0.06], [659, 0.06], [988, 0.14]], "triangle", 0.45],
	"game_over": [[[392, 0.15], [330, 0.15], [262, 0.45]], "triangle", 0.5],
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
