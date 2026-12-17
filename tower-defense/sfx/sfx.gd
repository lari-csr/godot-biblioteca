extends Node
## Sons gerados por código (sem arquivos). Uso: Sfx.play("hit").
## Ids: build, upgrade, sell, shoot, cannon, ice, boom, death, coin, base_hit, wave, win, lose, error, click.
## Autoload: os componentes não chamam isto; quem chama é a cena do jogo.

const RATE := 22050

@export var volume_db: float = -9.0
@export var enabled: bool = true
## Intervalo mínimo entre dois sons iguais.
@export var min_gap_ms: int = 45

var _sounds: Dictionary = {}
var _players: Array[AudioStreamPlayer] = []
var _next: int = 0
var _last: Dictionary = {}


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for i in 12:
		var p := AudioStreamPlayer.new()
		p.volume_db = volume_db
		add_child(p)
		_players.append(p)
	_sounds["build"] = _make([[0.0, 0.03], [330.0, 0.05], [494.0, 0.09]], "square", 0.25)
	_sounds["upgrade"] = _make([[523.0, 0.06], [659.0, 0.06], [988.0, 0.14]], "triangle", 0.45)
	_sounds["sell"] = _make([[1319.0, 0.05], [988.0, 0.05], [1760.0, 0.1]], "square", 0.2)
	_sounds["shoot"] = _make([[0.0, 0.02], [900.0, 0.02]], "square", 0.12)
	_sounds["cannon"] = _make([[0.0, 0.05], [90.0, 0.1]], "square", 0.3)
	_sounds["ice"] = _make([[1500.0, 0.03], [1100.0, 0.05]], "sine", 0.25)
	_sounds["boom"] = _make([[0.0, 0.18]], "square", 0.35)
	_sounds["death"] = _make([[500.0, 0.03], [250.0, 0.06]], "square", 0.18)
	_sounds["coin"] = _make([[1319.0, 0.03], [1760.0, 0.06]], "square", 0.12)
	_sounds["base_hit"] = _make([[160.0, 0.08], [110.0, 0.16]], "square", 0.4)
	_sounds["wave"] = _make([[392.0, 0.1], [523.0, 0.1], [659.0, 0.2]], "triangle", 0.45)
	_sounds["win"] = _make([[523.0, 0.1], [659.0, 0.1], [784.0, 0.1], [1047.0, 0.4]], "triangle", 0.5)
	_sounds["lose"] = _make([[392.0, 0.15], [330.0, 0.15], [262.0, 0.4]], "triangle", 0.5)
	_sounds["error"] = _make([[180.0, 0.06], [140.0, 0.1]], "square", 0.22)
	_sounds["click"] = _make([[700.0, 0.03]], "sine", 0.3)


func play(id: StringName, pitch: float = 1.0) -> void:
	if not enabled or not _sounds.has(id):
		return
	# evita o mesmo som várias vezes no mesmo instante (muitas torres atirando)
	var now := Time.get_ticks_msec()
	if now - int(_last.get(id, -1000)) < min_gap_ms:
		return
	_last[id] = now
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
