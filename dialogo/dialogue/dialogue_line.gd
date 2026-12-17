class_name DialogueLine
extends RefCounted
## Uma fala pronta para mostrar (já no idioma certo e com as variáveis).

var who: String = ""
var character: CharacterData
var display_name: String = ""
var name_color: Color = Color.WHITE
var mood: String = "normal"
## Texto com BBCode e pausas [wait=...].
var text: String = ""
## A entrada original do JSON (para campos extras, ex.: "bubble").
var entry: Dictionary = {}
