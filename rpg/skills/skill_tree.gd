class_name SkillTree
extends Node
## Habilidades liberadas com pontos. Confere pré-requisitos e nível.
## Passivas viram modificador no CharacterStats (fonte &"passives").

signal changed
signal learned_skill(skill: SkillData)

@export var skills: Array[SkillData] = []
@export var stats: CharacterStats
@export var points: int = 0

var learned: Dictionary = {}  ## id -> true


func is_learned(s: SkillData) -> bool:
	return learned.has(s.id)


## "" se pode liberar, senão o motivo.
func can_learn(s: SkillData) -> String:
	if is_learned(s):
		return "Já liberada"
	for r in s.requires:
		if not is_learned(r):
			return "Precisa de: " + r.display_name
	if stats and stats.level < s.required_level:
		return "Precisa do nível %d" % s.required_level
	if points < s.cost:
		return "Faltam pontos (%d)" % s.cost
	return ""


func learn(s: SkillData) -> bool:
	if can_learn(s) != "":
		return false
	points -= s.cost
	learned[s.id] = true
	_apply_passives()
	learned_skill.emit(s)
	changed.emit()
	return true


func add_points(n: int) -> void:
	points += n
	changed.emit()


func find(id: StringName) -> SkillData:
	for s in skills:
		if s.id == id:
			return s
	return null


func _apply_passives() -> void:
	if stats == null:
		return
	var mods := {}
	for s in skills:
		if s.kind == SkillData.Kind.PASSIVE and is_learned(s):
			for k in s.stat_mods:
				mods[k] = float(mods.get(k, 0.0)) + s.stat_mods[k]
	stats.set_modifier(&"passives", mods)


func to_dict() -> Dictionary:
	return {"learned": learned.keys(), "points": points}


func from_dict(d: Dictionary) -> void:
	learned.clear()
	for id in d.get("learned", []):
		learned[StringName(id)] = true
	points = int(d.get("points", 0))
	_apply_passives()
	changed.emit()
