extends Node
## Sons gerados por código (sem arquivos). Uso: Sfx.play("draw").
## Ids: draw, play, shuffle, flip, hover, select, error, hit, block, heal, win, lose.
## Autoload: os componentes não chamam isto; quem chama são as demos.

const RATE := 22050

@export var volume_db: float = -8.0
@export var enabled: bool = true

var _sounds: Dictionary = {}
var _players: Array[AudioStreamPlayer] = []
var _next: int = 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for i in 10:
		var p := AudioStreamPlayer.new()
		p.volume_db = volume_db
		add_child(p)
		_players.append(p)
	# Cada som: lista de [frequência, duração]. Frequência 0 = ruído.
	_sounds["draw"] = _make([[0.0, 0.06], [900.0, 0.03]], "noise", 0.35)
	_sounds["play"] = _make([[0.0, 0.04], [440.0, 0.05], [660.0, 0.08]], "triangle", 0.45)
	_sounds["shuffle"] = _make([[0.0, 0.03], [0.0, 0.02], [0.0, 0.03], [0.0, 0.02], [0.0, 0.03], [0.0, 0.02], [0.0, 0.04]], "noise", 0.3, true)
	_sounds["flip"] = _make([[0.0, 0.03], [700.0, 0.03]], "noise", 0.3)
	_sounds["hover"] = _make([[1200.0, 0.02]], "sine", 0.15)
	_sounds["select"] = _make([[880.0, 0.04]], "sine", 0.35)
	_sounds["error"] = _make([[180.0, 0.06], [140.0, 0.1]], "square", 0.25)
	_sounds["hit"] = _make([[0.0, 0.05], [110.0, 0.12]], "square", 0.4)
	_sounds["block"] = _make([[300.0, 0.04], [500.0, 0.1]], "triangle", 0.4)
	_sounds["heal"] = _make([[523.0, 0.06], [784.0, 0.06], [1047.0, 0.12]], "sine", 0.4)
	_sounds["win"] = _make([[523.0, 0.1], [659.0, 0.1], [784.0, 0.1], [1047.0, 0.3]], "triangle", 0.5)
	_sounds["lose"] = _make([[392.0, 0.15], [330.0, 0.15], [262.0, 0.35]], "triangle", 0.5)


func play(id: StringName, pitch: float = 1.0) -> void:
	if not enabled or not _sounds.has(id):
		return
	var p := _players[_next]
	_next = (_next + 1) % _players.size()
	p.stream = _sounds[id]
	p.pitch_scale = pitch * randf_range(0.95, 1.05)
	p.play()


## notes: [[frequência, duração], ...] em seguida. gaps: silêncio entre as notas.
func _make(notes: Array, wave: String, amp: float, gaps := false) -> AudioStreamWAV:
	var data := PackedByteArray()
	for n: Array in notes:
		var freq: float = n[0]
		var count := int(float(n[1]) * RATE)
		for i in count:
			var t := float(i) / RATE
			var ph := fmod(t * freq, 1.0)
			var v := 0.0
			if freq <= 0.0:
				v = randf_range(-1.0, 1.0)
			else:
				match wave:
					"square":
						v = 1.0 if ph < 0.5 else -1.0
					"triangle", "noise":
						v = 4.0 * absf(ph - 0.5) - 1.0
					_:
						v = sin(ph * TAU)
			# Envelope: ataque curto e queda até o fim da nota.
			var env := minf(1.0, i / (RATE * 0.003)) * (1.0 - float(i) / count)
			_put(data, v * env * amp)
		if gaps:
			for i in int(0.015 * RATE):
				_put(data, 0.0)
	var w := AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = RATE
	w.data = data
	return w


func _put(data: PackedByteArray, v: float) -> void:
	var s := int(clampf(v, -1.0, 1.0) * 32767.0)
	data.append(s & 0xFF)
	data.append((s >> 8) & 0xFF)
