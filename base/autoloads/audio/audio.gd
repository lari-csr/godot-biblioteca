extends Node
## Autoload "Audio": música, efeitos e volumes separados por bus (Music e SFX).
## Toca sons de interface automaticamente em todos os botões do jogo.

const MUSIC_BUS := &"Music"
const SFX_BUS := &"SFX"

@export var ui_click: AudioStream ## Som ao apertar um botão.
@export var ui_move: AudioStream ## Som ao mudar o foco (teclado/controle).
@export var ui_hover: AudioStream ## Som ao passar o mouse sobre um botão.
@export var sfx_voices := 8 ## Quantos efeitos podem tocar ao mesmo tempo.

var _music: AudioStreamPlayer
var _sfx: Array[AudioStreamPlayer] = []


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_ensure_bus(MUSIC_BUS)
	_ensure_bus(SFX_BUS)
	_music = AudioStreamPlayer.new()
	_music.bus = MUSIC_BUS
	add_child(_music)
	for i in sfx_voices:
		var p := AudioStreamPlayer.new()
		p.bus = SFX_BUS
		add_child(p)
		_sfx.append(p)
	get_tree().node_added.connect(_on_node_added)


## Cria o bus se ele não existir (assim não depende do default_bus_layout).
func _ensure_bus(bus_name: StringName) -> void:
	if AudioServer.get_bus_index(bus_name) != -1:
		return
	AudioServer.add_bus()
	var idx := AudioServer.bus_count - 1
	AudioServer.set_bus_name(idx, bus_name)
	AudioServer.set_bus_send(idx, &"Master")


func play_music(stream: AudioStream, restart := false) -> void:
	if stream == null:
		return
	if _music.stream == stream and _music.playing and not restart:
		return
	_music.stream = stream
	_music.play()


func stop_music() -> void:
	_music.stop()


func play_sfx(stream: AudioStream, pitch := 1.0) -> void:
	if stream == null:
		return
	# Usa a primeira voz livre; se todas estiverem ocupadas, reaproveita a primeira.
	var player := _sfx[0]
	for p in _sfx:
		if not p.playing:
			player = p
			break
	player.stream = stream
	player.pitch_scale = pitch
	player.play()


## Volume linear de 0.0 a 1.0.
func set_volume(bus_name: StringName, linear: float) -> void:
	var idx := AudioServer.get_bus_index(bus_name)
	if idx == -1:
		return
	AudioServer.set_bus_volume_db(idx, linear_to_db(maxf(linear, 0.0001)))
	AudioServer.set_bus_mute(idx, linear <= 0.001)


func get_volume(bus_name: StringName) -> float:
	var idx := AudioServer.get_bus_index(bus_name)
	if idx == -1 or AudioServer.is_bus_mute(idx):
		return 0.0
	return db_to_linear(AudioServer.get_bus_volume_db(idx))


func _on_node_added(node: Node) -> void:
	if node is BaseButton:
		var b := node as BaseButton
		b.pressed.connect(play_sfx.bind(ui_click))
		b.focus_entered.connect(_on_button_focus.bind(b))
		b.mouse_entered.connect(_on_button_hover.bind(b))
	elif node is Slider:
		(node as Slider).focus_entered.connect(play_sfx.bind(ui_move))


func _on_button_hover(b: BaseButton) -> void:
	if not b.disabled:
		play_sfx(ui_hover)


func _on_button_focus(b: BaseButton) -> void:
	# Foco dado pelo clique do mouse: o som do hover já tocou.
	if not b.is_hovered():
		play_sfx(ui_move)


func _exit_tree() -> void:
	# Evita aviso de recurso vazado ao fechar o jogo com música tocando.
	for p: AudioStreamPlayer in [_music] + _sfx:
		p.stop()
		p.stream = null
