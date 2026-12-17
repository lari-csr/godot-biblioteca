class_name QuestData
extends Resource
## Missão: quem dá, objetivos, recompensas e pré-requisito.

@export var id: StringName
@export var title: String = "Missão"
@export_multiline var description: String = ""
## Id do NPC que dá a missão.
@export var giver: StringName
## Id do NPC que recebe. Vazio = o mesmo que deu.
@export var turn_in: StringName
## Só aparece depois de concluir esta.
@export var requires: QuestData
@export var min_level: int = 1
@export var objectives: Array[QuestObjective] = []
## Itens entregues ao aceitar (ex.: a carta da entrega).
@export var start_items: Array[ItemAmount] = []

@export_group("Falas")
@export_multiline var offer_text: String = ""
@export_multiline var progress_text: String = "Ainda não terminou?"
@export_multiline var done_text: String = "Obrigado!"

@export_group("Recompensas")
@export var reward_xp: int = 0
@export var reward_gold: int = 0
@export var reward_items: Array[ItemAmount] = []
@export var reward_reputation: int = 0


func turn_in_npc() -> StringName:
	return turn_in if turn_in != &"" else giver


func rewards_text() -> String:
	var parts: Array[String] = []
	if reward_xp > 0:
		parts.append("%d XP" % reward_xp)
	if reward_gold > 0:
		parts.append("%d moedas" % reward_gold)
	for r in reward_items:
		parts.append("%s ×%d" % [r.item.display_name, r.count])
	if reward_reputation != 0:
		parts.append("%+d reputação" % reward_reputation)
	return ", ".join(parts)
