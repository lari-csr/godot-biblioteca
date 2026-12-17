extends Node
## Sons gerados por código (sem arquivos). Uso: Sfx.play("click", 1.1).
## Ids: click, buy, buy_big, upgrade, achievement, bonus_spawn, bonus_get, prestige, error, offline.
## Autoload: os componentes não chamam isto; quem chama é a cena do jogo.

const RATE := 22050

@export var volume_db: float = -8.0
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
	_sounds["click"] = _make([[520.0, 0.035], [380.0, 0.03]], "triangle", 0.5)
	_sounds["buy"] = _make([[660.0, 0.04], [880.0, 0.06]], "square", 0.22)
	_sounds["buy_big"] = _make([[110.0, 0.08], [440.0, 0.05], [660.0, 0.05], [880.0, 0.12]], "square", 0.28)
	_sounds["upgrade"] = _make([[523.0, 0.05], [784.0, 0.05], [1047.0, 0.12]], "triangle", 0.45)
	_sounds["achievement"] = _make([[784.0, 0.08], [988.0, 0.08], [1175.0, 0.08], [1568.0, 0.25]], "sine", 0.45)
	_sounds["bonus_spawn"] = _make([[1319.0, 0.04], [1568.0, 0.04], [1319.0, 0.04], [1568.0, 0.08]], "sine", 0.3)
	_sounds["bonus_get"] = _make([[880.0, 0.05], [1109.0, 0.05], [1319.0, 0.05], [1760.0, 0.2]], "triangle", 0.45)
	_sounds["prestige"] = _make([[262.0, 0.15], [330.0, 0.15], [392.0, 0.15], [523.0, 0.5]], "triangle", 0.5)
	_sounds["error"] = _make([[180.0, 0.06], [140.0, 0.1]], "square", 0.22)
	_sounds["offline"] = _make([[440.0, 0.1], [554.0, 0.1], [659.0, 0.25]], "sine", 0.4)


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
