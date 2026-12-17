class_name AchievementTracker
extends Node
## Confere as conquistas de tempos em tempos e libera as que foram atingidas.
## Quem guarda as liberadas é o Economy (para salvar e dar o bônus).

signal unlocked(data: AchievementData)

@export var economy: Economy
@export var achievements: Array[AchievementData] = []
## Segundos entre verificações.
@export var interval: float = 0.5

var _t: float = 0.0


func _process(delta: float) -> void:
	_t += delta
	if _t >= interval:
		_t = 0.0
		check()


func check() -> void:
	if economy == null:
		return
	for a in achievements:
		if not economy.achievements.has(a.id) and progress(a) >= 1.0:
			if economy.unlock_achievement(a.id):
				unlocked.emit(a)


func is_unlocked(a: AchievementData) -> bool:
	return economy.achievements.has(a.id)


## 0 a 1 (usa log para valores enormes).
func progress(a: AchievementData) -> float:
	if a.kind == AchievementData.Kind.LIFETIME_EARNED or a.kind == AchievementData.Kind.PPS:
		var v: Big = economy.lifetime_earned if a.kind == AchievementData.Kind.LIFETIME_EARNED else economy.pps()
		if v.gte(Big.of(a.value)):
			return 1.0
		return clampf(maxf(v.log10(), 0.0) / (log(a.value) / log(10.0)), 0.0, 0.99)
	return clampf(current(a) / a.value, 0.0, 1.0)


func current(a: AchievementData) -> float:
	match a.kind:
		AchievementData.Kind.CLICKS:
			return economy.total_clicks
		AchievementData.Kind.LIFETIME_EARNED:
			return economy.lifetime_earned.to_float()
		AchievementData.Kind.PPS:
			return economy.pps().to_float()
		AchievementData.Kind.GENERATOR_OWNED:
			return economy.count(a.generator) if a.generator else 0.0
		AchievementData.Kind.TOTAL_OWNED:
			return economy.total_owned()
		AchievementData.Kind.UPGRADES:
			return economy.bought.size()
		AchievementData.Kind.PRESTIGES:
			return economy.prestiges
		AchievementData.Kind.COMBO:
			return economy.best_combo
		AchievementData.Kind.BONUSES:
			return economy.bonuses_clicked
		AchievementData.Kind.PLAY_TIME:
			return economy.play_time
	return 0.0


func unlocked_count() -> int:
	var n := 0
	for a in achievements:
		if is_unlocked(a):
			n += 1
	return n
