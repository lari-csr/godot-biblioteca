extends Node
## Sons gerados por código (sem arquivos). Uso: Sfx.play("hit").
## Ids: hit, hurt, swing, pickup, coin, level, equip, use, craft, quest, error, open, close, cast, death, save.
## Autoload: os componentes não chamam isto; quem chama é a cena do jogo.

const RATE := 22050

@export var volume_db: float = -9.0
@export var enabled: bool = true

var _sounds: Dictionary = {}
var _players: Array[AudioStreamPlayer] = []
var _next: int = 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for i in 8:
		var p := AudioStreamPlayer.new()
		p.volume_db = volume_db
		add_child(p)
		_players.append(p)
	_sounds["hit"] = _make([[0.0, 0.04], [160.0, 0.05]], "square", 0.3)
	_sounds["hurt"] = _make([[300.0, 0.05], [200.0, 0.08]], "square", 0.3)
	_sounds["swing"] = _make([[0.0, 0.06]], "square", 0.15)
	_sounds["pickup"] = _make([[880.0, 0.04], [1175.0, 0.06]], "sine", 0.4)
	_sounds["coin"] = _make([[1319.0, 0.04], [1760.0, 0.1]], "square", 0.2)
	_sounds["level"] = _make([[523.0, 0.08], [659.0, 0.08], [784.0, 0.08], [1047.0, 0.3]], "triangle", 0.5)
	_sounds["equip"] = _make([[220.0, 0.04], [440.0, 0.06]], "square", 0.25)
	_sounds["use"] = _make([[600.0, 0.05], [900.0, 0.08]], "sine", 0.4)
	_sounds["craft"] = _make([[0.0, 0.03], [700.0, 0.05], [0.0, 0.03], [1000.0, 0.1]], "square", 0.25)
	_sounds["quest"] = _make([[659.0, 0.1], [784.0, 0.1], [988.0, 0.25]], "triangle", 0.45)
	_sounds["error"] = _make([[180.0, 0.06], [140.0, 0.1]], "square", 0.22)
	_sounds["open"] = _make([[500.0, 0.03], [700.0, 0.04]], "sine", 0.3)
	_sounds["close"] = _make([[700.0, 0.03], [500.0, 0.04]], "sine", 0.3)
	_sounds["cast"] = _make([[400.0, 0.05], [800.0, 0.05], [1200.0, 0.08]], "triangle", 0.35)
	_sounds["death"] = _make([[300.0, 0.06], [200.0, 0.08], [120.0, 0.15]], "square", 0.25)
	_sounds["save"] = _make([[880.0, 0.06], [660.0, 0.06], [880.0, 0.1]], "sine", 0.35)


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
