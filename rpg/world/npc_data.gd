class_name NpcData
extends Resource
## Um NPC: aparência, falas por reputação, rotina e o que oferece.

enum Role { NONE, SHOP, SMITH }

@export var id: StringName
@export var display_name: String = "Aldeão"
@export var shirt: Color = Color(0.4, 0.6, 0.9)
@export var hair: Color = Color(0.3, 0.2, 0.1)
@export var skin: Color = Color(0.95, 0.8, 0.65)
@export var role: Role = Role.NONE
@export var shop: ShopData
@export var recipes: Array[RecipeData] = []
@export var routine: Array[RoutineStep] = []

@export_group("Falas por reputação")
@export var hostile_lines: Array[String] = ["..."]
@export var neutral_lines: Array[String] = ["Olá."]
@export var friendly_lines: Array[String] = ["Que bom te ver!"]
@export var hero_lines: Array[String] = ["Nosso herói!"]


func line_for(tier: int) -> String:
	var list: Array[String] = [hostile_lines, neutral_lines, friendly_lines, hero_lines][tier]
	return list.pick_random() if not list.is_empty() else ""
