class_name RigDebugView
extends Node2D
## Desenha o esqueleto por cima do personagem: ossos, articulações, a
## articulação selecionada, os alvos de IK e as linhas até eles.
## Só lê o rig (não muda nada). Ligue e desligue com `show_bones`.

@export var rig: CharacterRig
@export var show_bones := true
@export var show_targets := true
@export var bone_color := Color(1.0, 1.0, 1.0, 0.85)
@export var ik_bone_color := Color(0.4, 1.0, 0.5, 0.9)
@export var selected_color := Color(1.0, 0.85, 0.2)
@export var target_color := Color(1.0, 0.35, 0.45)

## Articulação em destaque (o RigController preenche).
var selected_bone: StringName = &""
## Alvo sob o mouse ou sendo arrastado (realce).
var hot_limb: LimbIK


func _ready() -> void:
	z_index = 100  # sempre por cima das partes


func _process(_delta: float) -> void:
	queue_redraw()


func _draw() -> void:
	if rig == null or rig.skeleton == null:
		return
	var sk := rig.skeleton
	if show_bones:
		for n in sk.bone_names():
			var b := sk.find_rig_bone(n)
			var a := to_local(b.global_position)
			var tip := to_local(sk.bone_tip(n))
			var col := ik_bone_color if sk.is_ik_controlled(n) else bone_color
			_bone(a, tip, col)
		for n in sk.bone_names():
			var a := to_local(sk.find_rig_bone(n).global_position)
			draw_circle(a, 4.0, Color(0.1, 0.1, 0.15))
			draw_circle(a, 2.5, bone_color)
	if selected_bone != &"" and sk.find_rig_bone(selected_bone):
		var a := to_local(sk.find_rig_bone(selected_bone).global_position)
		draw_arc(a, 9.0, 0, TAU, 24, selected_color, 2.0)
		_bone(a, to_local(sk.bone_tip(selected_bone)), selected_color)
	if show_targets:
		for l in rig.limbs:
			_target(l)


## Osso como losango: largo perto da articulação, fino na ponta.
func _bone(a: Vector2, b: Vector2, col: Color) -> void:
	var d := b - a
	if d.length() < 1.0:
		return
	var side := d.orthogonal().normalized() * minf(5.0, d.length() * 0.15)
	var mid := a + d * 0.2
	var pts := PackedVector2Array([a, mid + side, b, mid - side])
	draw_colored_polygon(pts, Color(col, col.a * 0.35))
	pts.append(a)
	draw_polyline(pts, col, 1.5)


func _target(l: LimbIK) -> void:
	var t := to_local(l.global_position)
	var on := l.ik_enabled
	var col := target_color if on else Color(0.6, 0.6, 0.65, 0.5)
	if on:
		# Linha do ombro/quadril até o alvo; tracejada se estiver fora do alcance.
		var r := to_local(l.root_position())
		if l.is_in_reach():
			draw_line(r, t, Color(col, 0.35), 1.0)
		else:
			draw_dashed_line(r, t, Color(1, 0.6, 0.2, 0.8), 1.5, 6.0)
		draw_line(to_local(l.effector_position()), t, Color(col, 0.8), 1.0)
	var rad := 9.0 if l == hot_limb else 7.0
	draw_arc(t, rad, 0, TAU, 24, col, 2.0)
	draw_line(t + Vector2(-rad - 3, 0), t + Vector2(rad + 3, 0), col, 1.0)
	draw_line(t + Vector2(0, -rad - 3), t + Vector2(0, rad + 3), col, 1.0)
