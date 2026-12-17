class_name QuestObjective
extends Resource
## Um objetivo de missão.

enum Kind {
	KILL,     ## derrotar `amount` inimigos com id `target_id`
	COLLECT,  ## ter `amount` de `item` no inventário (sai na entrega)
	TALK,     ## falar com o NPC `target_id`
	DELIVER,  ## levar `amount` de `item` ao NPC `target_id`
}

@export var kind: Kind = Kind.KILL
@export var target_id: StringName
@export var item: ItemData
@export var amount: int = 1
## Texto no diário. Vazio = gerado.
@export var text: String = ""


func describe() -> String:
	if text != "":
		return text
	match kind:
		Kind.KILL: return "Derrotar %s" % target_id
		Kind.COLLECT: return "Coletar %s" % (item.display_name if item else "?")
		Kind.TALK: return "Falar com %s" % target_id
		Kind.DELIVER: return "Entregar %s a %s" % [item.display_name if item else "?", target_id]
	return ""
