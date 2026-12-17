@tool
class_name CharacterData
extends Resource
## Um personagem: nome, cor, voz e aparência do retrato.

enum Wave { SQUARE, TRIANGLE, SINE }

## Id usado no JSON ("who": "ana").
@export var id: StringName = &""
@export var display_name: String = "Nome"
## Cor do nome na caixa.
@export var name_color: Color = Color(1, 0.85, 0.4)
@export_group("Voz")
## Tom do bipe (Hz). Mais alto = voz mais aguda.
@export var voice_pitch: float = 440.0
@export var voice_wave: Wave = Wave.SQUARE
## Variação aleatória do tom a cada bipe (0 = sempre igual).
@export var voice_variation: float = 0.08
## Um bipe a cada quantas letras.
@export var voice_every: int = 2
@export_group("Retrato")
@export var skin_color: Color = Color(0.96, 0.8, 0.66)
@export var hair_color: Color = Color(0.35, 0.2, 0.1)
@export var eye_color: Color = Color(0.2, 0.35, 0.6)
@export var shirt_color: Color = Color(0.3, 0.55, 0.85)
## 0 curto, 1 comprido, 2 espetado.
@export_range(0, 2) var hair_style: int = 0
## Imagens por expressão (opcional): {"normal": tex, "happy": tex, ...}.
## Sem imagem, o retrato é desenhado com formas.
@export var portraits: Dictionary[String, Texture2D] = {}


## Normaliza o nome da expressão (aceita português e inglês).
static func mood_id(mood: String) -> String:
	match mood.to_lower():
		"feliz", "happy":
			return "happy"
		"triste", "sad":
			return "sad"
		"bravo", "brava", "angry":
			return "angry"
	return "normal"
