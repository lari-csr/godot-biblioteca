extends SceneTree
func _initialize() -> void:
	_go()
func _go() -> void:
	var m = load("res://demos/npc_map/npc_map.tscn").instantiate()
	m.save_path = "user://t_npc.cfg"
	root.add_child(m)
	await process_frame
	m.runner.line_started.connect(func(l): print("LINE ", l.text.left(40)))
	m.runner.choices_started.connect(func(o, t): print("CHOICES ", o.size()))
	m.runner.ended.connect(func(): print("END"))
	for c in m.get_children():
		if c is Talkable and c.start_node == "zilda":
			m._talk(c, null)
	await create_timer(2.5).timeout
	print("vars ", m.runner.state.vars)
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://t_npc.cfg"))
	quit()
