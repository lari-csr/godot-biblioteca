extends Node
## Sons gerados por código (sem arquivos). Uso: Sfx.play("hit").
## Ids: swing, combo, hit, hurt, die, dodge, block, parry, fail, skill, status, coin, key, heal, unlock, chest, door, break, button, push, enemy_die, backstab, alert, suspicious, ally, ally_down, room, room_clear, boss_roar, boss_hit, boss_slam, boss_phase, boss_die.
## Autoload: os componentes não chamam isto; quem chama é a cena do jogo, pelos sinais.

signal played(id: StringName)  ## útil para testes e debug

const RATE := 22050
## id: [[frequência, duração, frequência final (opcional)], ...], onda, volume.
## Frequência 0 = ruído. Ondas: square, triangle, sine.
const SOUNDS := {
	"swing": [[[0, 0.02], [500, 0.06, 200]], "triangle", 0.22],
	"combo": [[[0, 0.02], [700, 0.08, 250]], "square", 0.16],
	"hit": [[[0, 0.02], [250, 0.06, 90]], "square", 0.25],
	"hurt": [[[500, 0.06, 180], [0, 0.04]], "square", 0.28],
	"die": [[[600, 0.08, 300], [300, 0.3, 60]], "square", 0.3],
	"dodge": [[[0, 0.03], [300, 0.08, 900]], "sine", 0.25],
	"block": [[[0, 0.015], [1200, 0.04, 900]], "square", 0.12],
	"parry": [[[1568, 0.05], [2093, 0.12]], "triangle", 0.3],
	"fail": [[[200, 0.08], [150, 0.1]], "square", 0.12],
	"skill": [[[300, 0.15, 1200]], "sine", 0.3],
	"status": [[[400, 0.1, 250], [350, 0.1, 200]], "triangle", 0.25],
	"coin": [[[988, 0.04], [1319, 0.09]], "square", 0.1],
	"key": [[[784, 0.05], [1175, 0.05], [1568, 0.12]], "triangle", 0.3],
	"heal": [[[523, 0.06], [784, 0.12]], "sine", 0.35],
	"unlock": [[[0, 0.02], [600, 0.04], [0, 0.02], [900, 0.06]], "square", 0.15],
	"chest": [[[392, 0.06], [523, 0.06], [659, 0.06], [784, 0.15]], "triangle", 0.35],
	"door": [[[120, 0.2, 80]], "square", 0.2],
	"break": [[[0, 0.12]], "square", 0.2],
	"button": [[[800, 0.035]], "sine", 0.3],
	"push": [[[0, 0.06]], "sine", 0.12],
	"enemy_die": [[[400, 0.06, 150], [0, 0.06]], "square", 0.22],
	"backstab": [[[0, 0.02], [1000, 0.05, 200]], "square", 0.25],
	"alert": [[[880, 0.06], [1175, 0.1]], "square", 0.18],
	"suspicious": [[[600, 0.12, 750]], "sine", 0.25],
	"ally": [[[523, 0.07], [659, 0.07], [784, 0.12]], "sine", 0.35],
	"ally_down": [[[400, 0.1, 200]], "triangle", 0.3],
	"room": [[[0, 0.12]], "sine", 0.08],
	"room_clear": [[[523, 0.08], [659, 0.08], [784, 0.08], [1047, 0.2]], "triangle", 0.35],
	"boss_roar": [[[110, 0.4, 70]], "square", 0.25],
	"boss_hit": [[[0, 0.03], [200, 0.12, 80]], "square", 0.3],
	"boss_slam": [[[0, 0.2]], "square", 0.35],
	"boss_phase": [[[150, 0.15, 300], [300, 0.2, 120]], "square", 0.25],
	"boss_die": [[[0, 0.1], [300, 0.3, 40], [0, 0.3]], "square", 0.35],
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
