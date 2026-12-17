class_name Player
extends CharacterBody2D
## Jogador: anda, ataca, usa habilidades e itens.
## Os sistemas ficam nos nós filhos (Stats, Inventory, Equipment...).
## Sons e mensagens: a cena ouve os sinais.

signal attacked(hits: int)
signal hurt(amount: float, dodged: bool)
signal item_received(stack: ItemStack)
signal skill_cast(skill: SkillData)
signal item_used(item: ItemData)

@export var stats: CharacterStats
@export var status: StatusEffects
@export var inventory: Inventory
@export var equipment: Equipment
@export var wallet: Wallet
@export var skill_tree: SkillTree
@export var skill_bar: SkillBar
@export var interactor: Interactor

@export_group("Movimento e ataque")
@export var base_speed: float = 150.0
## Velocidade extra por ponto de agilidade (0,01 = +1%).
@export var speed_per_agility: float = 0.01
@export var attack_range: float = 48.0
@export_range(10, 360) var attack_arc_degrees: float = 110.0
@export var attack_cooldown: float = 0.45
@export var skin: Color = Color(0.95, 0.8, 0.65)
@export var hair: Color = Color(0.25, 0.15, 0.1)
@export var shirt: Color = Color(0.85, 0.85, 0.75)

var facing: Vector2 = Vector2.DOWN
var input_enabled: bool = true
var _attack_cd: float = 0.0
var _swing: float = 0.0
var _hurt_flash: float = 0.0
var _area_fx: float = 0.0
var _area_radius: float = 0.0
var _t: float = 0.0


func _ready() -> void:
	add_to_group(&"player")
	collision_layer = 1 << 1           # camada 2: jogador
	collision_mask = 1 | (1 << 2)      # mundo e inimigos
	var shape := CollisionShape2D.new()
	var c := CircleShape2D.new()
	c.radius = 12.0
	shape.shape = c
	add_child(shape)
	skill_bar.used.connect(_cast)
	skill_tree.learned_skill.connect(skill_bar.auto_assign)
	stats.leveled_up.connect(func(_l: int) -> void: skill_tree.add_points(1))
	status.ticked.connect(func(e: StatusEffectData, d: float) -> void:
		DamageNumber.spawn(get_parent(), global_position, str(int(d)), e.color))


func _physics_process(delta: float) -> void:
	_t += delta
	_attack_cd -= delta
	_swing = maxf(_swing - delta, 0.0)
	_hurt_flash = maxf(_hurt_flash - delta, 0.0)
	_area_fx = maxf(_area_fx - delta, 0.0)
	var dir := Vector2.ZERO
	if input_enabled and not stats.is_dead():
		dir = Input.get_vector("move_left", "move_right", "move_up", "move_down")
		if Input.is_action_pressed("attack"):
			attack()
		for i in 4:
			if Input.is_action_just_pressed("skill_%d" % (i + 1)):
				skill_bar.try_use(i)
		if Input.is_action_just_pressed("interact"):
			interactor.try_interact()
		if Input.is_action_just_pressed("potion"):
			quick_potion()
	if dir.length() > 0.1:
		facing = dir
	velocity = dir * speed()
	move_and_slide()
	queue_redraw()


func speed() -> float:
	return base_speed * (1.0 + stats.get_stat(Stat.AGILIDADE) * speed_per_agility) * stats.speed_mult()


## Dano de um golpe normal (força com ±10%).
func hit_power(mult: float = 1.0) -> float:
	return stats.get_stat(Stat.FORCA) * mult * randf_range(0.9, 1.1)


func attack() -> void:
	if _attack_cd > 0.0:
		return
	_attack_cd = attack_cooldown
	_swing = 0.2
	var hits := 0
	var half := deg_to_rad(attack_arc_degrees) / 2.0
	for e in get_tree().get_nodes_in_group(&"enemies"):
		var n := e as Node2D
		var to := n.global_position - global_position
		if to.length() <= attack_range + 14.0 and absf(facing.angle_to(to)) <= half:
			n.call("receive_hit", hit_power(), null, global_position)
			hits += 1
	attacked.emit(hits)


func _cast(s: SkillData, _index: int) -> void:
	match s.effect:
		SkillData.Effect.AREA:
			_area_fx = 0.3
			_area_radius = s.radius
			for e in get_tree().get_nodes_in_group(&"enemies"):
				var n := e as Node2D
				if n.global_position.distance_to(global_position) <= s.radius:
					n.call("receive_hit", hit_power(s.power), s.status, global_position)
		SkillData.Effect.PROJECTILE:
			var p := Projectile.new()
			p.direction = facing.normalized()
			p.damage = hit_power(s.power)
			p.effect = s.status
			p.color = s.color
			p.position = global_position + p.direction * 20.0
			get_parent().add_child(p)
		SkillData.Effect.HEAL:
			stats.heal(s.power)
			DamageNumber.spawn(get_parent(), global_position, "+%d" % int(s.power), Color(0.4, 1.0, 0.5))
		SkillData.Effect.BUFF:
			if s.status:
				status.apply(s.status)
	skill_cast.emit(s)


## Inimigo acertou. Pode desviar (agilidade) e a defesa reduz.
func receive_hit(raw: float, effect: StatusEffectData = null) -> void:
	if stats.is_dead():
		return
	var dmg := stats.take_hit(raw)
	if dmg > 0.0:
		_hurt_flash = 0.15
		DamageNumber.spawn(get_parent(), global_position, str(int(dmg)), Color(1, 0.4, 0.4))
		if effect:
			status.apply(effect)
	else:
		DamageNumber.spawn(get_parent(), global_position, "desviou", Color(0.7, 0.9, 1.0))
	hurt.emit(dmg, dmg <= 0.0)


## Chamado pelo Pickup. Devolve a sobra (o que não coube).
func receive_item(s: ItemStack) -> int:
	var left := inventory.add_stack(s.copy())
	if left < s.count:
		item_received.emit(s.copy(s.count - left))
	return left


## Usa o item do espaço i (consumível). Devolve false se não teve efeito.
func use_slot(i: int) -> bool:
	var s := inventory.get_slot(i)
	if s == null or s.item.type != ItemData.Type.CONSUMABLE:
		return false
	if not ItemUse.use(s.item, stats, status):
		return false
	inventory.take_at(i, 1)
	item_used.emit(s.item)
	return true


## Q: usa a primeira poção de vida.
func quick_potion() -> bool:
	for i in inventory.slots.size():
		var s := inventory.get_slot(i)
		if s and s.item.heal_hp > 0.0:
			return use_slot(i)
	return false


## Equipa o item do espaço i; o que estava equipado volta para o mesmo espaço.
func equip_slot(i: int) -> bool:
	var s := inventory.get_slot(i)
	if s == null or not equipment.can_equip(s):
		return false
	var prev := equipment.equip(s)
	inventory.set_slot(i, prev)
	return true


## Tira um equipamento e põe no primeiro espaço livre.
func unequip(slot: int) -> bool:
	if equipment.get_item(slot) == null or inventory.first_empty() < 0:
		return false
	inventory.add_stack(equipment.unequip(slot))
	return true


func _draw() -> void:
	var hat := Color(0, 0, 0, 0)
	var body := shirt
	var head := equipment.get_item(ItemData.Slot.HEAD) if equipment else null
	var armor := equipment.get_item(ItemData.Slot.BODY) if equipment else null
	var weapon := equipment.get_item(ItemData.Slot.WEAPON) if equipment else null
	if head:
		hat = head.item.color
	if armor:
		body = armor.item.color
	var moving := velocity.length() > 1.0
	var bob := absf(sin(_t * 12.0)) * -2.0 if moving else 0.0
	if _area_fx > 0.0:
		var k := 1.0 - _area_fx / 0.3
		draw_arc(Vector2.ZERO, _area_radius * (0.5 + k * 0.5), 0, TAU, 40, Color(1, 0.7, 0.3, 1.0 - k), 6.0)
	PersonDrawer.draw(self, skin, hair, body, facing, hat, bob)
	# arma: gira durante o golpe
	var base_angle := facing.angle()
	var swing := (_swing / 0.2 - 0.5) * 2.0 if _swing > 0.0 else 0.0
	var a := base_angle + swing * 1.2
	var wcol := weapon.item.color if weapon else Color(0.75, 0.6, 0.4)
	var len := 24.0 if weapon else 14.0
	var from := Vector2.from_angle(a) * 10.0
	draw_line(from, from + Vector2.from_angle(a) * len, wcol, 4.0 if weapon else 3.0)
	if _swing > 0.0:
		draw_arc(Vector2.ZERO, attack_range * 0.8, base_angle - 0.9, base_angle + 0.9, 16, Color(1, 1, 1, _swing * 2.0), 3.0)
	if _hurt_flash > 0.0:
		draw_circle(Vector2(0, -2), 18.0, Color(1, 0.2, 0.2, _hurt_flash * 3.0))
