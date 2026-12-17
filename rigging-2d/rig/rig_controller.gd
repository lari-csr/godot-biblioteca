class_name RigController
extends Node
## Interface de controle do rig (mouse e teclado). Não desenha nada e não
## conhece a UI: a UI chama os métodos públicos e escuta os sinais.
## - Clique perto de uma articulação: seleciona.
## - Clique e arraste um alvo de IK ligado: move o alvo.
## - Ações: rig_prev_joint / rig_next_joint, rig_rotate_ccw / rig_rotate_cw, rig_toggle_skeleton.

signal selection_changed(bone: StringName)
signal manual_offset_changed(bone: StringName, degrees: float)
signal ik_group_toggled(group: StringName, on: bool)
signal skeleton_visibility_changed(visible: bool)
signal target_drag_started(limb: LimbIK)
signal target_drag_ended(limb: LimbIK)

@export var rig: CharacterRig
@export var debug_view: RigDebugView
## Graus por segundo ao segurar as teclas de girar.
@export var rotate_speed := 90.0
## Distância (px) para pegar um alvo ou uma articulação com o mouse.
@export var pick_radius := 14.0

var selected_bone: StringName = &""
var dragging: LimbIK


func _ready() -> void:
	var names := rig.skeleton.bone_names()
	if not names.is_empty():
		select_bone.call_deferred(names[0])


## Seleciona uma articulação pelo nome.
func select_bone(bone: StringName) -> void:
	if rig.skeleton.find_rig_bone(bone) == null:
		return
	selected_bone = bone
	if debug_view:
		debug_view.selected_bone = bone
	selection_changed.emit(bone)


## Próxima (step = 1) ou anterior (-1) na hierarquia.
func select_step(step: int) -> void:
	var names := rig.skeleton.bone_names()
	var i := maxi(names.find(selected_bone), 0)
	select_bone(names[posmod(i + step, names.size())])


## Ajuste manual da articulação selecionada (graus, somado à pose).
func set_selected_offset(degrees: float) -> void:
	if selected_bone == &"":
		return
	rig.animator.set_manual_offset(selected_bone, degrees)
	manual_offset_changed.emit(selected_bone, degrees)


func get_selected_offset() -> float:
	return rig.animator.get_manual_offset(selected_bone)


## Gira a selecionada mais `degrees` (somando ao ajuste atual).
func rotate_selected(degrees: float) -> void:
	set_selected_offset(clampf(get_selected_offset() + degrees, -180.0, 180.0))


func clear_manual() -> void:
	rig.animator.clear_manual_offsets()
	manual_offset_changed.emit(selected_bone, 0.0)


## A articulação selecionada está presa pela IK (girar não faz efeito).
func selected_is_ik() -> bool:
	return rig.skeleton.is_ik_controlled(selected_bone)


func set_ik_group(group: StringName, on: bool) -> void:
	rig.set_ik_group(group, on)
	ik_group_toggled.emit(group, on)


func set_skeleton_visible(on: bool) -> void:
	if debug_view:
		debug_view.show_bones = on
	skeleton_visibility_changed.emit(on)


func is_skeleton_visible() -> bool:
	return debug_view != null and debug_view.show_bones


func _process(delta: float) -> void:
	var axis := Input.get_axis(&"rig_rotate_ccw", &"rig_rotate_cw")
	if axis != 0.0:
		rotate_selected(axis * rotate_speed * delta)
	if dragging:
		dragging.global_position = rig.get_global_mouse_position()
	elif debug_view:
		debug_view.hot_limb = _limb_at(rig.get_global_mouse_position())


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"rig_next_joint"):
		select_step(1)
	elif event.is_action_pressed(&"rig_prev_joint"):
		select_step(-1)
	elif event.is_action_pressed(&"rig_toggle_skeleton"):
		set_skeleton_visible(not is_skeleton_visible())
	var mb := event as InputEventMouseButton
	if mb == null or mb.button_index != MOUSE_BUTTON_LEFT:
		return
	if mb.pressed:
		var pos := rig.get_global_mouse_position()
		var l := _limb_at(pos)
		if l:
			dragging = l
			if debug_view:
				debug_view.hot_limb = l
			target_drag_started.emit(l)
		else:
			var b := _bone_at(pos)
			if b != &"":
				select_bone(b)
	elif dragging:
		var l := dragging
		dragging = null
		target_drag_ended.emit(l)


## Alvo de IK ligado mais perto do ponto (ou null).
func _limb_at(pos: Vector2) -> LimbIK:
	var best: LimbIK = null
	var best_d := pick_radius
	for l in rig.limbs:
		var d := l.global_position.distance_to(pos)
		if l.ik_enabled and d <= best_d:
			best = l
			best_d = d
	return best


## Articulação mais perto do ponto (ou vazio).
func _bone_at(pos: Vector2) -> StringName:
	var best: StringName = &""
	var best_d := pick_radius
	for n in rig.skeleton.bone_names():
		var d := rig.skeleton.find_rig_bone(n).global_position.distance_to(pos)
		if d <= best_d:
			best = n
			best_d = d
	return best
