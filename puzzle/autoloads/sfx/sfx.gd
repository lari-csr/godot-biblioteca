extends Node
## Sons gerados por código (sem arquivos): play("move"), tone(440).
## Ids: move, rotate, flip, correct, wrong, win, select, star.

const RATE := 22050

@export var volume_db: float = -6.0
@export var enabled: bool = true

var _sounds: Dictionary = {}
var _players: Array[AudioStreamPlayer] = []
var _next: int = 0
var _tones: Dictionary = {}


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for i in 12:
		var p := AudioStreamPlayer.new()
		p.volume_db = volume_db
		add_child(p)
		_players.append(p)
	_sounds["move"] = _make([[520.0, 0.05]], "square", 0.25)
	_sounds["rotate"] = _make([[700.0, 0.04], [900.0, 0.03]], "square", 0.2)
	_sounds["flip"] = _make([[300.0, 0.03], [600.0, 0.04]], "triangle", 0.4)
	_sounds["select"] = _make([[880.0, 0.04]], "sine", 0.35)
	_sounds["correct"] = _make([[660.0, 0.07], [990.0, 0.12]], "triangle", 0.45)
	_sounds["wrong"] = _make([[160.0, 0.08], [120.0, 0.14]], "square", 0.3)
	_sounds["win"] = _make([[523.0, 0.1], [659.0, 0.1], [784.0, 0.1], [1047.0, 0.3]], "triangle", 0.5)
	_sounds["star"] = _make([[1200.0, 0.05], [1600.0, 0.1]], "sine", 0.4)


func play(id: StringName, pitch: float = 1.0) -> void:
	if not enabled or not _sounds.has(id):
		return
	_start(_sounds[id], pitch)


## Nota de uma frequência (Genius). Guarda as notas já geradas.
func tone(freq: float, duration: float = 0.3) -> void:
	if not enabled:
		return
	var key := "%d_%d" % [int(freq), int(duration * 100)]
	if not _tones.has(key):
		_tones[key] = _make([[freq, duration]], "triangle", 0.5)
	_start(_tones[key], 1.0)


func _start(stream: AudioStream, pitch: float) -> void:
	var p := _players[_next]
	_next = (_next + 1) % _players.size()
	p.stream = stream
	p.pitch_scale = pitch
	p.play()


## notes: [[frequência, duração], ...] tocadas em seguida.
func _make(notes: Array, wave: String, amp: float) -> AudioStreamWAV:
	var data := PackedByteArray()
	for n: Array in notes:
		var freq: float = n[0]
		var count := int(float(n[1]) * RATE)
		for i in count:
			var t := float(i) / RATE
			var ph := fmod(t * freq, 1.0)
			var v := 0.0
			match wave:
				"square":
					v = 1.0 if ph < 0.5 else -1.0
				"triangle":
					v = 4.0 * absf(ph - 0.5) - 1.0
				_:
					v = sin(ph * TAU)
			# Envelope: ataque curto e queda até o fim da nota.
			var env := minf(1.0, i / (RATE * 0.005)) * (1.0 - float(i) / count)
			var s := int(clampf(v * env * amp, -1.0, 1.0) * 32767.0)
			data.append(s & 0xFF)
			data.append((s >> 8) & 0xFF)
	var w := AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = RATE
	w.stereo = false
	w.data = data
	return w
