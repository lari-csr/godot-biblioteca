extends SceneTree
# Monta res://dungeon/dungeon.tscn e res://menu/menu.tscn.
# As salas da masmorra são geradas quando a cena abre (dungeon.gd).
# godot --headless --path . -s res://tools/build_dungeon.gd

var root_node: Node


func own(n: Node) -> void:
	n.owner = root_node


func add(parent: Node, n: Node, n_name: String) -> Node:
	n.name = n_name
	parent.add_child(n)
	own(n)
	return n


func save(path: String) -> void:
	var ps := PackedScene.new()
	var err := ps.pack(root_node)
	if err == OK:
		err = ResourceSaver.save(ps, path)
	print(path, ": ", error_string(err))
	root_node.free()


func build_dungeon() -> void:
	var d := Node2D.new()
	d.name = "Dungeon"
	d.set_script(load("res://dungeon/dungeon.gd"))
	root_node = d
	var tileset := load("res://tiles/tileset.tres") as TileSet
	var fl := add(d, TileMapLayer.new(), "Floor") as TileMapLayer
	fl.tile_set = tileset
	add(d, Node2D.new(), "FloorObjects")
	var world := add(d, Node2D.new(), "World") as Node2D
	world.y_sort_enabled = true
	for n in ["Walls", "Decor"]:
		var l := add(world, TileMapLayer.new(), n) as TileMapLayer
		l.tile_set = tileset
		l.y_sort_enabled = true
		l.add_to_group("nav_source", true)
	var player := (load("res://player/player.tscn") as PackedScene).instantiate()
	add(world, player, "Player")
	add(d, Node2D.new(), "Rooms")
	add(d, NavigationRegion2D.new(), "Navigation")
	add(d, CanvasModulate.new(), "CanvasModulate")
	var cam := (load("res://room_camera/room_camera.tscn") as PackedScene).instantiate()
	cam.set("target", player)
	add(d, cam, "RoomCamera")
	var stop := Node.new()
	stop.set_script(load("res://hit_stop/hit_stop.gd"))
	add(d, stop, "HitStop")
	var hud := CanvasLayer.new()
	hud.set_script(load("res://level/hud.gd"))
	add(d, hud, "HUD")
	var enemies: Array[PackedScene] = []
	for p in ["enemy", "enemy", "shooter", "poison", "coward"]:
		enemies.append(load("res://enemy/%s.tscn" % p))
	d.set("enemy_scenes", enemies)
	d.set("guard_scene", load("res://enemy/guard.tscn"))
	d.set("boss_scene", load("res://boss/boss.tscn"))
	d.set("ally_scene", load("res://ally/ally.tscn"))
	d.set("door_scene", load("res://door/door.tscn"))
	d.set("chest_scene", load("res://chest/chest.tscn"))
	d.set("torch_scene", load("res://torch/torch.tscn"))
	d.set("room_scene", load("res://room/room.tscn"))
	d.set("key_item", load("res://pickup/items/key.tres"))
	d.set("treasure_item", load("res://pickup/items/coins_5.tres"))
	save("res://dungeon/dungeon.tscn")


func build_menu() -> void:
	var m := Control.new()
	m.name = "Menu"
	m.set_script(load("res://menu/menu.gd"))
	m.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root_node = m
	save("res://menu/menu.tscn")


func _initialize() -> void:
	build_dungeon()
	build_menu()
	ProjectSettings.set_setting("application/run/main_scene", "res://menu/menu.tscn")
	ProjectSettings.save()
	quit()
