class_name Voice
extends Node
## Bipes de "voz" enquanto o texto aparece. Cada personagem tem seu tom e onda.
## Uso: ligue character_typed do TypewriterLabel em on_character().

const RATE := 22050

@export var volume_db: float = -12.0
@export var enabled: bool = true
## Duração de cada bipe.
@export var blip_length: float = 0.05

var character: CharacterData
var _players: Array[AudioStreamPlayer] = []
var _next: int = 0
var _cache: Dictionary = {}


func _ready() -> void:
	for i in 4:
		var p := AudioStreamPlayer.new()
		p.volume_db = volume_db
		add_child(p)
		_players.append(p)


## Liga no sinal character_typed.
func on_character(ch: String, index: int) -> void:
	if not enabled or not character or ch.strip_edges() == "" or ch in [".", ",", "!", "?"]:
		return
	if index % maxi(character.voice_every, 1) != 0:
		return
	blip(character)


func blip(ch: CharacterData) -> void:
	var p := _players[_next]
	_next = (_next + 1) % _players.size()
	p.stream = _stream(ch.voice_wave)
	# O tom vem do pitch_scale: um som só por tipo de onda, base 440 Hz.
	p.pitch_scale = ch.voice_pitch / 440.0 * (1.0 + randf_range(-ch.voice_variation, ch.voice_variation))
	p.play()


func _stream(wave: CharacterData.Wave) -> AudioStreamWAV:
	if _cache.has(wave):
		return _cache[wave]
	var data := PackedByteArray()
	var count := int(blip_length * RATE)
	for i in count:
		var ph := fmod(float(i) / RATE * 440.0, 1.0)
		var v := 0.0
		match wave:
			CharacterData.Wave.SQUARE:
				v = 1.0 if ph < 0.5 else -1.0
			CharacterData.Wave.TRIANGLE:
				v = 4.0 * absf(ph - 0.5) - 1.0
			_:
				v = sin(ph * TAU)
		var env := minf(1.0, i / (RATE * 0.004)) * (1.0 - float(i) / count)
		var s := int(clampf(v * env * 0.35, -1.0, 1.0) * 32767.0)
		data.append(s & 0xFF)
		data.append((s >> 8) & 0xFF)
	var w := AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = RATE
	w.data = data
	_cache[wave] = w
	return w
