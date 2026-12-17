extends Node
## Sons gerados por código (sem arquivos). Uso: Sfx.play("shot").
## Autoload: os componentes não chamam isto; quem chama é a fase, pelos sinais.
##
## Tiro que não cansa ("shot"):
## - som curto e macio (triângulo, 30 ms), sem ruído agudo;
## - 3 variações sorteadas, com o tom variando um pouco;
## - intervalo mínimo entre dois iguais;
## - quanto mais tempo tocando sem parar, mais baixo fica (até fatigue_max_db).

signal played(id: StringName)  ## útil para testes e debug

const RATE := 22050
## id: [[frequência, duração, frequência final (opcional)], ...], onda, volume.
## Frequência 0 = ruído. Ondas: square, triangle, sine.
const SOUNDS := {
	"shot": [[[1250, 0.03, 700]], "triangle", 0.22],
	"shot_b": [[[1150, 0.03, 650]], "triangle", 0.22],
	"shot_c": [[[1350, 0.028, 760]], "triangle", 0.22],
	"laser": [[[260, 0.05, 240]], "square", 0.06],
	"missile": [[[0, 0.03], [300, 0.05, 520]], "sine", 0.16],
	"hit": [[[0, 0.012]], "square", 0.05],
	"graze": [[[2400, 0.02, 2600]], "sine", 0.08],
	"kill": [[[0, 0.06], [200, 0.08, 60]], "square", 0.18],
	"explode": [[[0, 0.14], [90, 0.35, 30]], "square", 0.32],
	"big_explode": [[[0, 0.3], [70, 0.7, 25]], "square", 0.45],
	"part_break": [[[0, 0.1], [400, 0.12, 80]], "square", 0.3],
	"die": [[[880, 0.08, 220], [0, 0.25]], "square", 0.32],
	"bomb": [[[60, 0.5, 300], [0, 0.3]], "triangle", 0.5],
	"powerup": [[[523, 0.05], [784, 0.05], [1047, 0.12]], "triangle", 0.35],
	"item": [[[988, 0.04], [1319, 0.08]], "square", 0.12],
	"weapon": [[[392, 0.06], [587, 0.06], [784, 0.14]], "square", 0.16],
	"alarm": [[[440, 0.18, 660], [440, 0.18, 660], [440, 0.18, 660]], "square", 0.2],
	"phase": [[[660, 0.08], [440, 0.2]], "triangle", 0.4],
	"respawn": [[[330, 0.06], [494, 0.06], [659, 0.1]], "sine", 0.35],
	"result": [[[523, 0.1], [659, 0.1], [784, 0.1], [1047, 0.35]], "triangle", 0.45],
	"game_over": [[[392, 0.15], [330, 0.15], [262, 0.45]], "triangle", 0.5],
}
## Variações sorteadas para cada id (evita a repetição exata).
const VARIANTS := {"shot": ["shot", "shot_b", "shot_c"]}

@export var volume_db := -8.0
@export var enabled := true
## Intervalo mínimo entre dois sons iguais (evita estouro com muitos tiros).
@export var min_gap_ms := 45
## Ids que ficam mais baixos quando tocam sem parar.
@export var fatigue_ids: Array[StringName] = [&"shot", &"laser", &"hit"]
## Quanto baixa a cada repetição seguida (dB) e o máximo.
@export var fatigue_step_db := 0.25
@export var fatigue_max_db := 7.0
## Pausa (ms) que zera o cansaço.
@export var fatigue_reset_ms := 250

var _sounds := {}
var _players: Array[AudioStreamPlayer] = []
var _next := 0
var _last := {}
var _streak := {}


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for i in 16:
		var p := AudioStreamPlayer.new()
		add_child(p)
		_players.append(p)
	for id: String in SOUNDS:
		var d: Array = SOUNDS[id]
		_sounds[StringName(id)] = _make(d[0], d[1], d[2])


## random_pitch: variação aleatória (0,05 = ±5%).
func play(id: StringName, pitch := 1.0, random_pitch := 0.0) -> void:
	if not _can_play(id):
		return
	var sound := id
	if VARIANTS.has(String(id)):
		sound = StringName((VARIANTS[String(id)] as Array).pick_random())
	var p := _players[_next]
	_next = (_next + 1) % _players.size()
	p.stream = _sounds[sound]
	p.pitch_scale = pitch * (1.0 + randf_range(-random_pitch, random_pitch))
	p.volume_db = volume_db - _fatigue(id)
	p.play()
	played.emit(id)


func has_sound(id: StringName) -> bool:
	return _sounds.has(id)


func _can_play(id: StringName) -> bool:
	if not enabled or not _sounds.has(id):
		return false
	var now := Time.get_ticks_msec()
	var last := int(_last.get(id, -100000))
	if now - last < min_gap_ms:
		return false
	# Tocou de novo logo em seguida: aumenta o cansaço; pausou: zera.
	_streak[id] = int(_streak.get(id, 0)) + 1 if now - last < fatigue_reset_ms else 0
	_last[id] = now
	return true


func _fatigue(id: StringName) -> float:
	if not fatigue_ids.has(id):
		return 0.0
	return minf(float(_streak.get(id, 0)) * fatigue_step_db, fatigue_max_db)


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
			var env := minf(1.0, i / (RATE * 0.003)) * (1.0 - t) * (1.0 - t)  # ataque curto, cai rápido
			var s := int(clampf(v * env * amp, -1.0, 1.0) * 32767.0)
			data.append(s & 0xFF)
			data.append((s >> 8) & 0xFF)
	var w := AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = RATE
	w.data = data
	return w
