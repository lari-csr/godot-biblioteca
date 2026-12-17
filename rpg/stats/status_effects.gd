class_name StatusEffects
extends Node
## Efeitos ativos num personagem: conta o tempo, aplica dano por tempo e
## manda os modificadores para o CharacterStats (fonte &"status").

signal applied(effect: StatusEffectData)
signal expired(effect: StatusEffectData)
signal ticked(effect: StatusEffectData, damage: float)
signal changed

@export var stats: CharacterStats

## Cada um: {effect, time, tick}
var active: Array[Dictionary] = []


## Aplica (ou renova) um efeito. duration < 0 usa a do Resource.
func apply(effect: StatusEffectData, duration: float = -1.0) -> void:
	var t := effect.duration if duration < 0.0 else duration
	for a in active:
		if (a.effect as StatusEffectData).id == effect.id:
			a.time = maxf(float(a.time), t)
			changed.emit()
			return
	active.append({"effect": effect, "time": t, "tick": effect.tick_interval})
	_push()
	applied.emit(effect)


func has(id: StringName) -> bool:
	for a in active:
		if (a.effect as StatusEffectData).id == id:
			return true
	return false


func remove(id: StringName) -> void:
	for a in active:
		if (a.effect as StatusEffectData).id == id:
			active.erase(a)
			expired.emit(a.effect)
			_push()
			return


## Tira os efeitos ruins (antídoto).
func clear_debuffs() -> void:
	var keep: Array[Dictionary] = []
	for a in active:
		if (a.effect as StatusEffectData).is_debuff:
			expired.emit(a.effect)
		else:
			keep.append(a)
	active = keep
	_push()


func clear() -> void:
	active.clear()
	_push()


func _process(delta: float) -> void:
	if active.is_empty():
		return
	var ended: Array[Dictionary] = []
	for a in active:
		var e: StatusEffectData = a.effect
		a.time = float(a.time) - delta
		if e.damage_per_tick > 0.0:
			a.tick = float(a.tick) - delta
			if float(a.tick) <= 0.0:
				a.tick = float(a.tick) + e.tick_interval
				if stats and not stats.is_dead():
					stats.take_true_damage(e.damage_per_tick)
					ticked.emit(e, e.damage_per_tick)
		if float(a.time) <= 0.0:
			ended.append(a)
	for a in ended:
		active.erase(a)
		expired.emit(a.effect)
	if not ended.is_empty():
		_push()


func _push() -> void:
	if stats:
		var mods := {}
		var speed := 1.0
		for a in active:
			var e: StatusEffectData = a.effect
			speed *= e.speed_mult
			for s in e.stat_mods:
				mods[s] = float(mods.get(s, 0.0)) + e.stat_mods[s]
		if speed != 1.0:
			mods[Stat.SPEED_MULT] = speed
		stats.set_modifier(&"status", mods)
	changed.emit()
