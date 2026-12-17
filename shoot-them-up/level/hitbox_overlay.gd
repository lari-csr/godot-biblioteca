class_name HitboxOverlay
extends Node2D
## Debug: desenha as áreas de colisão de quem está nos grupos e os caminhos (Path2D).
## Filho do Playfield. Os tiros desenham as próprias (ShotPool.show_hitboxes).

@export var enemy_group: StringName = &"shmup_enemy"
@export var player_group: StringName = &"shmup_player"
@export var path_group: StringName = &"shmup_path"


func _process(_delta: float) -> void:
	if visible:
		queue_redraw()


func _draw() -> void:
	for n in get_tree().get_nodes_in_group(path_group):
		var p := n as Path2D
		var pts := PackedVector2Array()
		for q in p.curve.get_baked_points():
			pts.append(to_local(p.to_global(q)))
		if pts.size() > 1:
			draw_polyline(pts, Color(1, 1, 0, 0.35), 1.0)
	for n in get_tree().get_nodes_in_group(enemy_group):
		var e := n as Node2D
		var on: bool = e.call(&"can_be_hit")
		draw_arc(to_local(e.global_position), float(e.get(&"hit_radius")), 0, TAU, 20, Color(1, 0.3, 0.3) if on else Color(0.5, 0.5, 0.5), 1.0)
	for n in get_tree().get_nodes_in_group(player_group):
		var s := n as Node2D
		var pos := to_local(s.global_position)
		draw_arc(pos, float(s.get(&"graze_radius")), 0, TAU, 24, Color(0.3, 0.8, 1, 0.6), 1.0)
		draw_circle(pos, float(s.get(&"hit_radius")), Color(0, 1, 0))
