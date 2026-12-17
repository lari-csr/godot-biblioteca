extends SceneTree
## Gera os personagens. Rodar: godot --headless --path . -s res://tools/build_characters.gd

func _initialize() -> void:
	DirAccess.make_dir_recursive_absolute("res://data/characters")
	var W := CharacterData.Wave
	# id, nome, cor do nome, tom, onda, pele, cabelo, olhos, roupa, estilo de cabelo
	var defs := [
		["ana", "Ana", Color(1, 0.6, 0.55), 560.0, W.TRIANGLE, Color(0.98, 0.82, 0.7), Color(0.75, 0.25, 0.15), Color(0.25, 0.55, 0.35), Color(0.95, 0.75, 0.3), 1],
		["beto", "Beto", Color(0.55, 0.75, 1), 210.0, W.SQUARE, Color(0.75, 0.55, 0.4), Color(0.12, 0.1, 0.1), Color(0.3, 0.2, 0.1), Color(0.3, 0.45, 0.8), 2],
		["zilda", "Dona Zilda", Color(0.85, 0.7, 1), 330.0, W.SINE, Color(0.95, 0.8, 0.7), Color(0.85, 0.85, 0.88), Color(0.4, 0.3, 0.6), Color(0.6, 0.35, 0.6), 1],
		["tito", "Tito", Color(0.6, 1, 0.6), 160.0, W.SQUARE, Color(0.9, 0.7, 0.55), Color(0.4, 0.3, 0.2), Color(0.2, 0.2, 0.2), Color(0.3, 0.5, 0.3), 0],
		["voce", "Você", Color(1, 1, 0.7), 400.0, W.TRIANGLE, Color(0.96, 0.8, 0.66), Color(0.3, 0.2, 0.15), Color(0.2, 0.35, 0.6), Color(0.85, 0.35, 0.35), 0],
	]
	for d in defs:
		var c := CharacterData.new()
		c.id = StringName(d[0])
		c.display_name = d[1]
		c.name_color = d[2]
		c.voice_pitch = d[3]
		c.voice_wave = d[4]
		c.skin_color = d[5]
		c.hair_color = d[6]
		c.eye_color = d[7]
		c.shirt_color = d[8]
		c.hair_style = d[9]
		ResourceSaver.save(c, "res://data/characters/%s.tres" % d[0])
	print("personagens: ", defs.size())
	quit()
