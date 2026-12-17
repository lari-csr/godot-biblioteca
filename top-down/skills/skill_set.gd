class_name SkillSet
extends Node
## Lista de habilidades e o tempo de recarga de cada uma.
## try_use(i) confere recarga e stamina; quem usa executa o efeito.

signal used(index: int, skill: SkillData)
## Não deu: "recarga" ou "stamina".
signal failed(index: int, reason: String)

@export var skills: Array[SkillData] = []
## Opcional: gasta stamina daqui.
@export var stamina: Stamina

var _cooldowns: Array[float] = []


func _ready() -> void:
	_cooldowns.resize(skills.size())
	_cooldowns.fill(0.0)


func _physics_process(delta: float) -> void:
	for i in _cooldowns.size():
		_cooldowns[i] = maxf(0.0, _cooldowns[i] - delta)


func try_use(i: int) -> bool:
	if i < 0 or i >= skills.size():
		return false
	var s := skills[i]
	if _cooldowns[i] > 0.0:
		failed.emit(i, "recarga")
		return false
	if stamina and not stamina.spend(s.stamina_cost):
		failed.emit(i, "stamina")
		return false
	_cooldowns[i] = s.cooldown
	used.emit(i, s)
	return true


## Segundos que faltam (0 = pronta).
func remaining(i: int) -> float:
	return _cooldowns[i] if i < _cooldowns.size() else 0.0


## 0 = pronta, 1 = acabou de usar.
func cooldown_ratio(i: int) -> float:
	if i >= skills.size() or skills[i].cooldown <= 0.0:
		return 0.0
	return _cooldowns[i] / skills[i].cooldown


func reset_cooldowns() -> void:
	_cooldowns.fill(0.0)
