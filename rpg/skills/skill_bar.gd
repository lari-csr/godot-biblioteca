class_name SkillBar
extends Node
## Barra de atalhos (teclas 1 a 4): confere mana e recarga e avisa `used`.
## Quem executa o efeito é o personagem (ouve o sinal).

signal changed
signal used(skill: SkillData, index: int)
signal failed(skill: SkillData, reason: String)

@export var tree: SkillTree
@export var stats: CharacterStats
@export var size: int = 4

var slots: Array[SkillData] = []
var cooldowns: Dictionary = {}  ## id -> segundos restantes


func _ready() -> void:
	slots.resize(size)


func assign(index: int, s: SkillData) -> void:
	if s == null or not s.is_active():
		return
	for i in slots.size():
		if slots[i] == s:
			slots[i] = null
	slots[index] = s
	changed.emit()


## Põe no primeiro espaço livre (ao liberar uma ativa nova).
func auto_assign(s: SkillData) -> void:
	if not s.is_active() or slots.has(s):
		return
	var i := slots.find(null)
	if i >= 0:
		assign(i, s)


func try_use(index: int) -> bool:
	var s := slots[index] if index < slots.size() else null
	if s == null:
		return false
	if tree and not tree.is_learned(s):
		failed.emit(s, "Não liberada")
		return false
	if cooldown_left(s) > 0.0:
		failed.emit(s, "Recarregando")
		return false
	if stats and not stats.use_mp(s.mana_cost):
		failed.emit(s, "Sem mana")
		return false
	cooldowns[s.id] = s.cooldown
	used.emit(s, index)
	return true


func cooldown_left(s: SkillData) -> float:
	return float(cooldowns.get(s.id, 0.0))


## 1 = acabou de usar, 0 = pronta.
func cooldown_ratio(s: SkillData) -> float:
	return clampf(cooldown_left(s) / s.cooldown, 0.0, 1.0) if s.cooldown > 0.0 else 0.0


func _process(delta: float) -> void:
	for id in cooldowns.keys():
		cooldowns[id] = float(cooldowns[id]) - delta
		if float(cooldowns[id]) <= 0.0:
			cooldowns.erase(id)


func to_dict() -> Dictionary:
	var ids: Array = []
	for s in slots:
		ids.append(String(s.id) if s else "")
	return {"slots": ids}


func from_dict(d: Dictionary) -> void:
	slots.clear()
	slots.resize(size)
	var ids: Array = d.get("slots", [])
	for i in mini(ids.size(), size):
		if str(ids[i]) != "" and tree:
			slots[i] = tree.find(StringName(ids[i]))
	cooldowns.clear()
	changed.emit()
