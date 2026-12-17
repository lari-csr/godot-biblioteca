class_name CharacterStats
extends Node
## Atributos, vida, mana, XP e nível. Serve para jogador e inimigos.
## Valor final = base (com nível) + pontos distribuídos + modificadores
## (equipamento, passivas, status...). Cada fonte de bônus usa set_modifier().

signal changed
signal hp_changed(hp: float, max_hp: float)
signal mp_changed(mp: float, max_mp: float)
signal xp_changed(xp: int, needed: int)
signal leveled_up(level: int)
## amount = dano real (0 se desviou).
signal damaged(amount: float, dodged: bool)
signal died

@export var base: StatsData
@export var curve: LevelCurve
@export var level: int = 1
## Quanto cada ponto de defesa reduz do dano.
@export var defense_factor: float = 0.5
## Chance de desviar por ponto de agilidade (0,01 = 1%).
@export var dodge_per_agility: float = 0.01
@export var max_dodge: float = 0.35

var xp: int = 0
var points: int = 0
var allocated: Dictionary = {}   ## stat -> pontos
var modifiers: Dictionary = {}   ## fonte -> {stat: valor}
var hp: float = 1.0
var mp: float = 0.0


func _ready() -> void:
	if base == null:
		base = StatsData.new()
	if curve == null:
		curve = LevelCurve.new()
	hp = max_hp()
	mp = max_mp()


# --- valores ---

func get_stat(s: StringName) -> float:
	return base_value(s) + allocated_value(s) + modifier_total(s)


func base_value(s: StringName) -> float:
	return base.value(s, level)


func allocated_value(s: StringName) -> float:
	return int(allocated.get(s, 0)) * curve.point_value(s)


func modifier_total(s: StringName) -> float:
	var t := 0.0
	for src in modifiers:
		t += float((modifiers[src] as Dictionary).get(s, 0.0))
	return t


func modifier_value(source: StringName, s: StringName) -> float:
	return float((modifiers.get(source, {}) as Dictionary).get(s, 0.0))


func max_hp() -> float:
	return maxf(get_stat(Stat.VIDA), 1.0)


func max_mp() -> float:
	return maxf(get_stat(Stat.MANA), 0.0)


## Multiplicador de velocidade (lentidão, pressa).
func speed_mult() -> float:
	var m := 1.0
	for src in modifiers:
		m *= float((modifiers[src] as Dictionary).get(Stat.SPEED_MULT, 1.0))
	return m


func dodge_chance() -> float:
	return minf(get_stat(Stat.AGILIDADE) * dodge_per_agility, max_dodge)


## Troca os bônus de uma fonte (ex.: &"equip"). Dicionário vazio remove.
func set_modifier(source: StringName, mods: Dictionary) -> void:
	if mods.is_empty():
		modifiers.erase(source)
	else:
		modifiers[source] = mods
	hp = minf(hp, max_hp())
	mp = minf(mp, max_mp())
	changed.emit()
	hp_changed.emit(hp, max_hp())
	mp_changed.emit(mp, max_mp())


# --- XP e nível ---

func xp_needed() -> int:
	return curve.xp_for(level)


func add_xp(amount: int) -> void:
	if level >= curve.max_level:
		return
	xp += amount
	while xp >= xp_needed() and level < curve.max_level:
		xp -= xp_needed()
		level += 1
		points += curve.points_per_level
		hp = max_hp()
		mp = max_mp()
		leveled_up.emit(level)
		changed.emit()
		hp_changed.emit(hp, max_hp())
		mp_changed.emit(mp, max_mp())
	xp_changed.emit(xp, xp_needed())


## Gasta 1 ponto num atributo.
func allocate(s: StringName) -> bool:
	if points <= 0:
		return false
	points -= 1
	allocated[s] = int(allocated.get(s, 0)) + 1
	if s == Stat.VIDA:
		hp += curve.point_value(s)
	elif s == Stat.MANA:
		mp += curve.point_value(s)
	changed.emit()
	hp_changed.emit(hp, max_hp())
	mp_changed.emit(mp, max_mp())
	return true


# --- vida e mana ---

func is_dead() -> bool:
	return hp <= 0.0


## Golpe: pode desviar; a defesa reduz. Devolve o dano causado.
func take_hit(raw: float, can_dodge: bool = true) -> float:
	if is_dead():
		return 0.0
	if can_dodge and randf() < dodge_chance():
		damaged.emit(0.0, true)
		return 0.0
	var dmg := maxf(1.0, roundf(raw - get_stat(Stat.DEFESA) * defense_factor))
	take_true_damage(dmg)
	return dmg


## Dano que ignora defesa (veneno, queimadura).
func take_true_damage(amount: float) -> void:
	if is_dead():
		return
	hp = maxf(hp - amount, 0.0)
	damaged.emit(amount, false)
	hp_changed.emit(hp, max_hp())
	if hp <= 0.0:
		died.emit()


func heal(amount: float) -> void:
	hp = minf(hp + amount, max_hp())
	hp_changed.emit(hp, max_hp())


func restore_mp(amount: float) -> void:
	mp = minf(mp + amount, max_mp())
	mp_changed.emit(mp, max_mp())


func use_mp(amount: float) -> bool:
	if mp < amount:
		return false
	mp -= amount
	mp_changed.emit(mp, max_mp())
	return true


func full_restore() -> void:
	hp = max_hp()
	mp = max_mp()
	hp_changed.emit(hp, max_hp())
	mp_changed.emit(mp, max_mp())


# --- salvar ---

func to_dict() -> Dictionary:
	return {"level": level, "xp": xp, "points": points, "allocated": allocated.duplicate(),
		"hp": hp, "mp": mp}


func from_dict(d: Dictionary) -> void:
	level = int(d.get("level", 1))
	xp = int(d.get("xp", 0))
	points = int(d.get("points", 0))
	allocated.clear()
	var a: Dictionary = d.get("allocated", {})
	for k in a:
		allocated[StringName(k)] = int(a[k])
	changed.emit()
	hp = minf(float(d.get("hp", max_hp())), max_hp())
	mp = minf(float(d.get("mp", max_mp())), max_mp())
	hp_changed.emit(hp, max_hp())
	mp_changed.emit(mp, max_mp())
	xp_changed.emit(xp, xp_needed())
