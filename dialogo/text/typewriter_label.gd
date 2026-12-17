class_name TypewriterLabel
extends RichTextLabel
## RichTextLabel que escreve letra por letra. Entende as pausas [wait=0.5].
## complete() mostra tudo de uma vez.

signal typing_finished
## Uma letra apareceu (a voz usa para bipar).
signal character_typed(character: String, index: int)

## Letras por segundo.
@export var chars_per_second: float = 40.0
## Pausa extra depois de . ! ? (vírgula: metade).
@export var punctuation_pause: float = 0.15
## Multiplica a velocidade (configuração do jogador).
var speed_scale: float = 1.0

var _pauses: Dictionary = {}
var _plain: String = ""
var _typing: bool = false
var _acc: float = 0.0
var _wait: float = 0.0


func _ready() -> void:
	bbcode_enabled = true
	scroll_active = false
	mouse_filter = Control.MOUSE_FILTER_IGNORE


## Mostra o texto (já com BBCode) e começa a digitar.
func show_text(raw: String, vars: Dictionary = {}) -> void:
	var r := TextParser.parse(raw, vars)
	text = r.bbcode
	_pauses = r.pauses
	_plain = get_parsed_text()
	visible_characters = 0
	_acc = 0.0
	_wait = _pauses.get(0, 0.0)
	_typing = true
	if _plain.is_empty():
		complete()


func is_typing() -> bool:
	return _typing


func complete() -> void:
	visible_characters = -1
	if _typing:
		_typing = false
		typing_finished.emit()


func _process(delta: float) -> void:
	if not _typing:
		return
	if _wait > 0.0:
		_wait -= delta
		return
	_acc += delta * chars_per_second * maxf(speed_scale, 0.05)
	while _acc >= 1.0 and _typing:
		_acc -= 1.0
		visible_characters += 1
		var idx := visible_characters - 1
		var ch := _plain[idx] if idx < _plain.length() else ""
		character_typed.emit(ch, idx)
		if visible_characters >= _plain.length():
			complete()
			return
		var p: float = _pauses.get(visible_characters, 0.0)
		if ch in [".", "!", "?"]:
			p += punctuation_pause
		elif ch == ",":
			p += punctuation_pause * 0.5
		if p > 0.0:
			_wait = p
			_acc = 0.0
			return
