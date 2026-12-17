extends SceneTree
# Cria os .tres de efeitos de status e habilidades.
# godot --headless --path . -s res://tools/build_data.gd


func effect(id: String, name: String, props: Dictionary) -> StatusEffectData:
	var e := StatusEffectData.new()
	e.id = StringName(id)
	e.display_name = name
	for k: String in props:
		e.set(k, props[k])
	var path := "res://status_effects/effects/%s.tres" % id
	print(path, ": ", error_string(ResourceSaver.save(e, path)))
	return load(path)


func skill(id: String, name: String, props: Dictionary) -> void:
	var s := SkillData.new()
	s.id = StringName(id)
	s.display_name = name
	for k: String in props:
		s.set(k, props[k])
	var path := "res://skills/data/%s.tres" % id
	print(path, ": ", error_string(ResourceSaver.save(s, path)))


func _init() -> void:
	DirAccess.make_dir_recursive_absolute("res://status_effects/effects")
	DirAccess.make_dir_recursive_absolute("res://skills/data")
	effect("poison", "Veneno", {duration = 4.0, damage = 1, tick_interval = 2.0, color = Color(0.45, 0.9, 0.3), tint = 0.45})
	var burn := effect("burn", "Queimadura", {duration = 2.5, damage = 1, tick_interval = 1.0, color = Color(1.0, 0.5, 0.15), tint = 0.55})
	effect("slow", "Lentidão", {duration = 2.5, speed_mult = 0.45, color = Color(0.45, 0.55, 1.0), tint = 0.35})
	effect("freeze", "Congelado", {duration = 1.4, speed_mult = 0.0, freezes = true, reapply_delay = 2.0, color = Color(0.6, 0.95, 1.0), tint = 0.7})
	skill("spin", "Giro", {kind = SkillData.Kind.SPIN, cooldown = 3.0, stamina_cost = 25.0, damage = 1,
		color = Color(0.95, 0.95, 0.6)})
	skill("dash", "Investida", {kind = SkillData.Kind.DASH, cooldown = 4.0, stamina_cost = 20.0, damage = 1,
		color = Color(0.55, 0.85, 1.0)})
	skill("fireball", "Bola de fogo", {kind = SkillData.Kind.FIREBALL, cooldown = 5.0, stamina_cost = 15.0, damage = 1,
		effect = burn, color = Color(1.0, 0.5, 0.2)})
	quit()
