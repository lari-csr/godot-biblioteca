class_name Economy
extends Node
## Coração do clicker: pontos, geradores, melhorias, bônus temporários,
## prestígio, conquistas desbloqueadas e estatísticas.
## Não desenha nada: a interface lê daqui e chama os métodos.

signal clicked(amount: Big)
signal generator_bought(gen: GeneratorData, amount: int, cost: Big)
signal upgrade_bought(upgrade: UpgradeData)
signal buffs_changed
signal prestiged(gain: Big)
signal achievement_unlocked(id: StringName)
## Depois de carregar o save, de um prestígio ou de apagar tudo.
signal state_reset

@export var config: EconomyConfig
## Desligue para pausar a produção.
@export var running: bool = true

# --- estado salvo ---
var points: Big = Big.zero()
var run_earned: Big = Big.zero()       ## ganho nesta rodada (zera no prestígio)
var lifetime_earned: Big = Big.zero()  ## ganho desde sempre
var click_earned: Big = Big.zero()     ## ganho só com cliques (sempre)
var prestige_points: Big = Big.zero()
var owned: Dictionary = {}         ## id do gerador -> quantidade
var bought: Dictionary = {}        ## id da melhoria -> true
var achievements: Dictionary = {}  ## id da conquista -> true
var total_clicks: int = 0
var run_clicks: int = 0
var play_time: float = 0.0
var run_time: float = 0.0
var bonuses_clicked: int = 0
var best_combo: int = 0
var prestiges: int = 0

## Bônus temporários: {id, title, prod, click, time, duration}. Não são salvos.
var buffs: Array[Dictionary] = []

# --- cache (recalculado quando algo muda) ---
var _dirty: bool = true
var _pps: Big = Big.zero()
var _gen_mult: Dictionary = {}
var _click_mult: float = 1.0
var _click_pps: float = 0.0
var _global: Big = Big.of(1.0)


func _process(delta: float) -> void:
	if not running:
		return
	play_time += delta
	run_time += delta
	_tick_buffs(delta)
	var gain := pps().mul_f(delta)
	if not gain.is_zero():
		earn(gain)


func earn(amount: Big) -> void:
	points = points.add(amount)
	run_earned = run_earned.add(amount)
	lifetime_earned = lifetime_earned.add(amount)


## Um clique no objeto principal. combo_mult vem do ComboCounter.
func click(combo_mult: float = 1.0) -> Big:
	var v := click_value().mul_f(combo_mult)
	earn(v)
	click_earned = click_earned.add(v)
	total_clicks += 1
	run_clicks += 1
	clicked.emit(v)
	return v


func mark_dirty() -> void:
	_dirty = true


# --- valores calculados ---

## Pontos por segundo de todos os geradores.
func pps() -> Big:
	_refresh()
	return _pps


## Pontos de um clique (sem combo).
func click_value() -> Big:
	_refresh()
	var c := Big.of(config.click_base * _click_mult).mul(_global).mul_f(buff_click())
	if _click_pps > 0.0:
		c = c.add(_pps.mul_f(_click_pps))
	return c


## Produção por segundo de um gerador (todas as unidades).
func generator_pps(g: GeneratorData) -> Big:
	_refresh()
	var n := count(g)
	if n == 0:
		return Big.zero()
	return Big.of(g.base_production * n * float(_gen_mult.get(g.id, 1.0))).mul(_global).mul_f(buff_prod())


## Produção de uma unidade, para mostrar no botão.
func generator_unit_pps(g: GeneratorData) -> Big:
	_refresh()
	return Big.of(g.base_production * float(_gen_mult.get(g.id, 1.0))).mul(_global).mul_f(buff_prod())


## Prestígio × conquistas (vale para clique e produção).
func global_mult() -> Big:
	_refresh()
	return _global


func prestige_mult() -> Big:
	return Big.of(1.0).add(prestige_points.mul_f(config.prestige_bonus))


func achievement_mult() -> float:
	return 1.0 + achievements.size() * config.achievement_bonus


func buff_prod() -> float:
	var m := 1.0
	for b in buffs:
		m *= float(b.prod)
	return m


func buff_click() -> float:
	var m := 1.0
	for b in buffs:
		m *= float(b.click)
	return m


func _refresh() -> void:
	if not _dirty:
		return
	_dirty = false
	_click_mult = 1.0
	_click_pps = 0.0
	var all := 1.0
	_gen_mult.clear()
	for u in config.upgrades:
		if not bought.has(u.id):
			continue
		match u.effect:
			UpgradeData.Effect.CLICK_MULT:
				_click_mult *= u.value
			UpgradeData.Effect.CLICK_FROM_PPS:
				_click_pps += u.value
			UpgradeData.Effect.ALL_MULT:
				all *= u.value
			UpgradeData.Effect.GENERATOR_MULT:
				if u.generator:
					_gen_mult[u.generator.id] = float(_gen_mult.get(u.generator.id, 1.0)) * u.value
	for g in config.generators:
		_gen_mult[g.id] = float(_gen_mult.get(g.id, 1.0)) * all
	_global = prestige_mult().mul_f(achievement_mult())
	_pps = Big.zero()
	for g in config.generators:
		_pps = _pps.add(generator_pps(g))


# --- geradores ---

func count(g: GeneratorData) -> int:
	return int(owned.get(g.id, 0))


func total_owned() -> int:
	var t := 0
	for g in config.generators:
		t += count(g)
	return t


func cost_of(g: GeneratorData, amount: int) -> Big:
	return g.cost(count(g), amount)


func max_buy(g: GeneratorData) -> int:
	return g.max_affordable(count(g), points)


## O gerador aparece quando a rodada chega perto do preço, ou se já tem algum.
func is_revealed(g: GeneratorData) -> bool:
	return count(g) > 0 or run_earned.gte(Big.of(g.base_cost * config.reveal_fraction))


func buy(g: GeneratorData, amount: int) -> bool:
	if amount <= 0:
		return false
	var c := cost_of(g, amount)
	if points.lt(c):
		return false
	_spend(c)
	owned[g.id] = count(g) + amount
	_dirty = true
	generator_bought.emit(g, amount, c)
	return true


func _spend(c: Big) -> void:
	points = points.sub(c)
	if points.m < 0.0:
		points = Big.zero()


# --- melhorias ---

func is_unlocked(u: UpgradeData) -> bool:
	match u.unlock:
		UpgradeData.Unlock.GENERATOR_OWNED:
			return u.generator != null and count(u.generator) >= int(u.unlock_value)
		UpgradeData.Unlock.RUN_EARNED:
			return run_earned.gte(Big.of(u.unlock_value))
		UpgradeData.Unlock.CLICKS:
			return run_clicks >= int(u.unlock_value)
	return true


## Melhorias liberadas e ainda não compradas, da mais barata para a mais cara.
func available_upgrades() -> Array[UpgradeData]:
	var list: Array[UpgradeData] = []
	for u in config.upgrades:
		if not bought.has(u.id) and is_unlocked(u):
			list.append(u)
	list.sort_custom(func(a: UpgradeData, b: UpgradeData) -> bool: return a.cost < b.cost)
	return list


func buy_upgrade(u: UpgradeData) -> bool:
	if bought.has(u.id) or not is_unlocked(u):
		return false
	var c := Big.of(u.cost)
	if points.lt(c):
		return false
	_spend(c)
	bought[u.id] = true
	_dirty = true
	upgrade_bought.emit(u)
	return true


# --- bônus temporários ---

## Mesmo id substitui o anterior (renova o tempo).
func add_buff(id: StringName, title: String, prod: float, click_mult: float, duration: float) -> void:
	for b in buffs:
		if b.id == id:
			buffs.erase(b)
			break
	buffs.append({"id": id, "title": title, "prod": prod, "click": click_mult,
		"time": duration, "duration": duration})
	_dirty = true
	buffs_changed.emit()


func _tick_buffs(delta: float) -> void:
	if buffs.is_empty():
		return
	var ended := false
	for b in buffs:
		b.time = float(b.time) - delta
		ended = ended or float(b.time) <= 0.0
	if ended:
		buffs = buffs.filter(func(b: Dictionary) -> bool: return float(b.time) > 0.0)
		_dirty = true
		buffs_changed.emit()


# --- prestígio ---

## Pontos de prestígio que `earned` vale no total.
func prestige_total_for(earned: Big) -> Big:
	if earned.lt(Big.of(config.prestige_base)):
		return Big.zero()
	var ratio := earned.log10() - log(config.prestige_base) / log(10.0)
	return Big.pow10(ratio * config.prestige_exponent).mul_f(config.prestige_scale).floored()


## Quanto ganharia recomeçando agora.
func prestige_gain() -> Big:
	var g := prestige_total_for(lifetime_earned).sub(prestige_points)
	return g if g.m > 0.0 else Big.zero()


## Pontos de sempre necessários para o próximo ponto de prestígio.
func next_prestige_at() -> Big:
	var target := prestige_points.add(prestige_gain()).add(Big.of(1.0))
	# inverso da fórmula: base × (alvo / escala) ^ (1 / expoente)
	return target.div_f(config.prestige_scale).pow_f(1.0 / config.prestige_exponent).mul_f(config.prestige_base)


func can_prestige() -> bool:
	return prestige_gain().gte(Big.of(1.0))


func do_prestige() -> bool:
	if not can_prestige():
		return false
	var gain := prestige_gain()
	prestige_points = prestige_points.add(gain)
	prestiges += 1
	_reset_run()
	prestiged.emit(gain)
	state_reset.emit()
	return true


func _reset_run() -> void:
	points = Big.zero()
	run_earned = Big.zero()
	owned.clear()
	bought.clear()
	buffs.clear()
	run_clicks = 0
	run_time = 0.0
	_dirty = true
	buffs_changed.emit()


## Apaga tudo, inclusive prestígio, conquistas e estatísticas.
func hard_reset() -> void:
	_reset_run()
	lifetime_earned = Big.zero()
	click_earned = Big.zero()
	prestige_points = Big.zero()
	achievements.clear()
	total_clicks = 0
	play_time = 0.0
	bonuses_clicked = 0
	best_combo = 0
	prestiges = 0
	state_reset.emit()


# --- conquistas e estatísticas ---

func unlock_achievement(id: StringName) -> bool:
	if achievements.has(id):
		return false
	achievements[id] = true
	_dirty = true
	achievement_unlocked.emit(id)
	return true


func register_combo(n: int) -> void:
	best_combo = maxi(best_combo, n)


func register_bonus() -> void:
	bonuses_clicked += 1


# --- offline ---

## Ganho com o jogo fechado: produção × tempo (limitado) × eficiência. Não soma sozinho.
func offline_gain(seconds: float) -> Big:
	var t := minf(seconds, config.offline_max_hours * 3600.0)
	return pps().mul_f(t * config.offline_efficiency)


# --- salvar ---

func to_dict() -> Dictionary:
	return {
		"points": points.to_save(), "run_earned": run_earned.to_save(),
		"lifetime_earned": lifetime_earned.to_save(), "click_earned": click_earned.to_save(),
		"prestige_points": prestige_points.to_save(),
		"owned": owned.duplicate(), "bought": bought.keys(), "achievements": achievements.keys(),
		"total_clicks": total_clicks, "run_clicks": run_clicks,
		"play_time": play_time, "run_time": run_time,
		"bonuses_clicked": bonuses_clicked, "best_combo": best_combo, "prestiges": prestiges,
	}


func from_dict(d: Dictionary) -> void:
	points = Big.parse(str(d.get("points", "0")))
	run_earned = Big.parse(str(d.get("run_earned", "0")))
	lifetime_earned = Big.parse(str(d.get("lifetime_earned", "0")))
	click_earned = Big.parse(str(d.get("click_earned", "0")))
	prestige_points = Big.parse(str(d.get("prestige_points", "0")))
	owned.clear()
	var o: Dictionary = d.get("owned", {})
	for k in o:
		owned[StringName(k)] = int(o[k])
	bought.clear()
	for k in d.get("bought", []):
		bought[StringName(k)] = true
	achievements.clear()
	for k in d.get("achievements", []):
		achievements[StringName(k)] = true
	total_clicks = int(d.get("total_clicks", 0))
	run_clicks = int(d.get("run_clicks", 0))
	play_time = float(d.get("play_time", 0.0))
	run_time = float(d.get("run_time", 0.0))
	bonuses_clicked = int(d.get("bonuses_clicked", 0))
	best_combo = int(d.get("best_combo", 0))
	prestiges = int(d.get("prestiges", 0))
	buffs.clear()
	_dirty = true
	state_reset.emit()
