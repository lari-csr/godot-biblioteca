extends Node
## Sons da interface gerados por código (sem arquivos). Uso: Sfx.play("select").
## Ids: select, confirm, error, right, wrong, item, door, tick, end.
## Autoload: os componentes não chamam isto; quem chama são as demos.

const RATE := 22050

@export var volume_db: float = -8.0
@export var enabled: bool = true

var _sounds: Dictionary = {}
var _players: Array[AudioStreamPlayer] = []
var _next: int = 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for i in 6:
		var p := AudioStreamPlayer.new()
		p.volume_db = volume_db
		add_child(p)
		_players.append(p)
	_sounds["select"] = _make([[880.0, 0.04]], "sine", 0.35)
	_sounds["confirm"] = _make([[660.0, 0.05], [990.0, 0.07]], "triangle", 0.4)
	_sounds["error"] = _make([[180.0, 0.06], [140.0, 0.1]], "square", 0.25)
	_sounds["right"] = _make([[660.0, 0.07], [990.0, 0.14]], "triangle", 0.45)
	_sounds["wrong"] = _make([[220.0, 0.1], [165.0, 0.18]], "square", 0.3)
	_sounds["item"] = _make([[784.0, 0.06], [1047.0, 0.06], [1319.0, 0.12]], "sine", 0.4)
	_sounds["door"] = _make([[0.0, 0.12], [90.0, 0.15]], "square", 0.3)
	_sounds["tick"] = _make([[1500.0, 0.015]], "square", 0.15)
	_sounds["end"] = _make([[523.0, 0.12], [659.0, 0.12], [784.0, 0.12], [1047.0, 0.35]], "triangle", 0.5)


func play(id: StringName, pitch: float = 1.0) -> void:
	if not enabled or not _sounds.has(id):
		return
	var p := _players[_next]
	_next = (_next + 1) % _players.size()
	p.stream = _sounds[id]
	p.pitch_scale = pitch
	p.play()


## notes: [[frequência, duração], ...]. Frequência 0 = ruído.
func _make(notes: Array, wave: String, amp: float) -> AudioStreamWAV:
	var data := PackedByteArray()
	for n: Array in notes:
		var freq: float = n[0]
		var count := int(float(n[1]) * RATE)
		for i in count:
			var ph := fmod(float(i) / RATE * freq, 1.0)
			var v := randf_range(-1.0, 1.0) if freq <= 0.0 else (
				(1.0 if ph < 0.5 else -1.0) if wave == "square" else (
				4.0 * absf(ph - 0.5) - 1.0 if wave == "triangle" else sin(ph * TAU)))
			var env := minf(1.0, i / (RATE * 0.003)) * (1.0 - float(i) / count)
			var s := int(clampf(v * env * amp, -1.0, 1.0) * 32767.0)
			data.append(s & 0xFF)
			data.append((s >> 8) & 0xFF)
	var w := AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = RATE
	w.data = data
	return w
