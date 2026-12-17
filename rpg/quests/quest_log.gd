class_name QuestLog
extends Node
## Diário de missões: estado, progresso, entregas e recompensas.
## Avise os eventos com notify_kill() e notify_talk().
## inventory/stats/wallet/reputation são opcionais (coleta e recompensas).

signal changed
signal accepted(quest: QuestData)
signal objective_done(quest: QuestData, index: int)
signal completed(quest: QuestData)

enum State { LOCKED, AVAILABLE, ACTIVE, READY, DONE }

@export var quests: Array[QuestData] = []
@export var inventory: Inventory
@export var stats: CharacterStats
@export var wallet: Wallet
@export var reputation: Reputation

## Nomes para mostrar (id do NPC -> nome). Opcional.
var npc_names: Dictionary = {}
var status: Dictionary = {}    ## id -> "active" | "done"
var progress: Dictionary = {}  ## id -> Array[int] (um por objetivo)


func _ready() -> void:
	if inventory:
		inventory.changed.connect(changed.emit)


func find(id: StringName) -> QuestData:
	for q in quests:
		if q.id == id:
			return q
	return null


func npc_name(id: StringName) -> String:
	return str(npc_names.get(id, id))


func state(q: QuestData) -> State:
	var st := str(status.get(q.id, ""))
	if st == "done":
		return State.DONE
	if st == "active":
		return State.READY if is_complete(q) else State.ACTIVE
	if q.requires and str(status.get(q.requires.id, "")) != "done":
		return State.LOCKED
	if stats and stats.level < q.min_level:
		return State.LOCKED
	return State.AVAILABLE


func available_from(npc: StringName) -> Array[QuestData]:
	return quests.filter(func(q: QuestData) -> bool: return q.giver == npc and state(q) == State.AVAILABLE)


func ready_for(npc: StringName) -> Array[QuestData]:
	return quests.filter(func(q: QuestData) -> bool: return q.turn_in_npc() == npc and state(q) == State.READY)


func active_for(npc: StringName) -> Array[QuestData]:
	return quests.filter(func(q: QuestData) -> bool: return q.turn_in_npc() == npc and state(q) == State.ACTIVE)


func in_journal() -> Array[QuestData]:
	return quests.filter(func(q: QuestData) -> bool: return status.has(q.id))


## "!" tem missão para dar, "?" tem missão para entregar, "" nada.
func marker_for(npc: StringName) -> String:
	if not ready_for(npc).is_empty():
		return "?"
	if not available_from(npc).is_empty():
		return "!"
	return ""


func accept(q: QuestData) -> bool:
	if state(q) != State.AVAILABLE:
		return false
	status[q.id] = "active"
	var p: Array[int] = []
	p.resize(q.objectives.size())
	progress[q.id] = p
	if inventory:
		for it in q.start_items:
			inventory.add_item(it.item, it.count)
	accepted.emit(q)
	changed.emit()
	return true


## Vector2i(tem, precisa).
func objective_progress(q: QuestData, i: int) -> Vector2i:
	var o := q.objectives[i]
	if str(status.get(q.id, "")) == "done":
		return Vector2i(o.amount, o.amount)
	if o.kind == QuestObjective.Kind.COLLECT and inventory and o.item:
		return Vector2i(mini(inventory.count_item(o.item), o.amount), o.amount)
	var p: Array = progress.get(q.id, [])
	return Vector2i(int(p[i]) if i < p.size() else 0, o.amount)


func is_complete(q: QuestData) -> bool:
	for i in q.objectives.size():
		var pr := objective_progress(q, i)
		if pr.x < pr.y:
			return false
	return true


func notify_kill(enemy_id: StringName) -> void:
	_bump(func(o: QuestObjective) -> bool: return o.kind == QuestObjective.Kind.KILL and o.target_id == enemy_id, 1)


## Falar com um NPC conclui TALK e faz as entregas (DELIVER) se tiver os itens.
func notify_talk(npc: StringName) -> void:
	_bump(func(o: QuestObjective) -> bool: return o.kind == QuestObjective.Kind.TALK and o.target_id == npc, 1)
	for q in quests:
		if str(status.get(q.id, "")) != "active":
			continue
		for i in q.objectives.size():
			var o := q.objectives[i]
			if o.kind == QuestObjective.Kind.DELIVER and o.target_id == npc and inventory and o.item:
				var pr := objective_progress(q, i)
				if pr.x < pr.y and inventory.has_item(o.item, o.amount):
					inventory.remove_item(o.item, o.amount)
					_set_progress(q, i, o.amount)


func _bump(match_fn: Callable, n: int) -> void:
	for q in quests:
		if str(status.get(q.id, "")) != "active":
			continue
		for i in q.objectives.size():
			var o := q.objectives[i]
			if match_fn.call(o):
				var pr := objective_progress(q, i)
				if pr.x < pr.y:
					_set_progress(q, i, mini(pr.x + n, pr.y))


func _set_progress(q: QuestData, i: int, v: int) -> void:
	var p: Array = progress.get(q.id, [])
	p[i] = v
	progress[q.id] = p
	if v >= q.objectives[i].amount:
		objective_done.emit(q, i)
	changed.emit()


## Entrega: tira os itens de coleta, dá as recompensas e conclui.
func turn_in(q: QuestData) -> bool:
	if state(q) != State.READY:
		return false
	if inventory:
		for o in q.objectives:
			if o.kind == QuestObjective.Kind.COLLECT and o.item:
				inventory.remove_item(o.item, o.amount)
		for r in q.reward_items:
			inventory.add_item(r.item, r.count)
	if stats:
		stats.add_xp(q.reward_xp)
	if wallet:
		wallet.add(q.reward_gold)
	if reputation and q.reward_reputation != 0:
		reputation.add(q.reward_reputation)
	status[q.id] = "done"
	completed.emit(q)
	changed.emit()
	return true


func to_dict() -> Dictionary:
	return {"status": status.duplicate(), "progress": progress.duplicate(true)}


func from_dict(d: Dictionary) -> void:
	status.clear()
	progress.clear()
	var st: Dictionary = d.get("status", {})
	for k in st:
		status[StringName(k)] = str(st[k])
	var pr: Dictionary = d.get("progress", {})
	for k in pr:
		var arr: Array[int] = []
		for v in pr[k]:
			arr.append(int(v))
		progress[StringName(k)] = arr
	changed.emit()
