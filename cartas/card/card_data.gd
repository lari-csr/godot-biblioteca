class_name CardData
extends Resource
## Os dados de uma carta. A cena card_view.tscn mostra isto.

enum Type { ATTACK, SKILL, POWER, CREATURE }
enum Target { NONE, ENEMY }

@export var id: StringName = &""
@export var display_name: String = "Carta"
@export var cost: int = 1
@export var type: Type = Type.ATTACK
## ENEMY: precisa escolher um alvo com a seta. NONE: solta na mesa.
@export var target: Target = Target.NONE
@export_group("Arte")
## Imagem da arte. Vazia: desenha o ícone abaixo.
@export var art: Texture2D
@export var art_icon: CardArt.Icon = CardArt.Icon.SWORD
@export var art_color: Color = Color(0.8, 0.3, 0.25)
@export_group("Texto e efeitos")
## Vazio: o texto sai dos efeitos ("Causa 6 de dano.").
@export_multiline var description: String = ""
@export var effects: Array[EffectData] = []
## Sai do jogo depois de jogada (vai para "removidas").
@export var exhaust: bool = false
@export_group("Atributos")
## Para a demo de comparar: {"Força": 7, ...}. Vazio nas cartas de batalha.
@export var stats: Dictionary[String, int] = {}


func needs_target() -> bool:
	return target == Target.ENEMY


func text() -> String:
	var t := description
	if t == "":
		var parts: PackedStringArray = []
		for e in effects:
			if e:
				parts.append(e.describe())
		t = " ".join(parts)
	if exhaust:
		t += "\nRemovida ao jogar."
	return t


func type_name() -> String:
	return ["Ataque", "Habilidade", "Poder", "Criatura"][type]


func type_color() -> Color:
	return [Color(0.75, 0.25, 0.22), Color(0.25, 0.5, 0.78), Color(0.6, 0.35, 0.75), Color(0.35, 0.6, 0.3)][type]
