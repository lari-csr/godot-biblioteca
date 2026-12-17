class_name ItemData
extends Resource
## Um item: nome, ícone, tipo, raridade, preço, atributos e se empilha.
## Equipamentos têm atributos sorteados dentro de stat_ranges (mín, máx).

enum Type { MATERIAL, CONSUMABLE, EQUIPMENT, QUEST }
enum Slot { NONE, HEAD, BODY, WEAPON, ACCESSORY }
enum Rarity { COMMON, RARE, EPIC }
enum Icon { SWORD, HELMET, ARMOR, RING, AMULET, POTION, ORE, HERB, LEATHER, FANG, SILK, SLIME, LETTER, HOOD }

const RARITY_COLORS: Array[Color] = [Color(0.85, 0.85, 0.85), Color(0.35, 0.65, 1.0), Color(0.75, 0.4, 1.0)]
const RARITY_NAMES: Array[String] = ["Comum", "Raro", "Épico"]
const SLOT_NAMES: Array[String] = ["-", "Cabeça", "Corpo", "Arma", "Acessório"]
const TYPE_NAMES: Array[String] = ["Material", "Consumível", "Equipamento", "Missão"]

@export var id: StringName
@export var display_name: String = "Item"
@export_multiline var description: String = ""
@export var type: Type = Type.MATERIAL
@export var slot: Slot = Slot.NONE
@export var rarity: Rarity = Rarity.COMMON
@export var icon: Icon = Icon.ORE
@export var color: Color = Color.WHITE
## Preço de compra na loja (a venda paga menos).
@export var price: int = 10
@export var stackable: bool = true
@export var max_stack: int = 20
## Atributo -> Vector2(mínimo, máximo). Sorteado quando o item é criado.
@export var stat_ranges: Dictionary[StringName, Vector2] = {}

@export_group("Uso (consumíveis)")
@export var heal_hp: float = 0.0
@export var heal_mp: float = 0.0
@export var apply_status: StatusEffectData
@export var cures_debuffs: bool = false


func is_equipment() -> bool:
	return type == Type.EQUIPMENT and slot != Slot.NONE


func rarity_color() -> Color:
	return RARITY_COLORS[rarity]


func rarity_name() -> String:
	return RARITY_NAMES[rarity]
