class_name CharacterRig
extends Node2D
## Raiz de um personagem com rig. Junta o esqueleto, o animador e os membros
## e oferece uma API curta para o jogo. Estrutura esperada (filhos, nesta ordem):
##   RigSkeleton (Skeleton2D com Bone2D + BoneShape), RigAnimator, LimbIK...
## O resto (qual osso é qual, poses, membros) vem das cenas e dos Resources.

@export var skeleton: RigSkeleton
@export var animator: RigAnimator

## Membros com IK (filhos LimbIK, achados no _ready se a lista estiver vazia).
var limbs: Array[LimbIK] = []


func _ready() -> void:
	for c in get_children():
		if c is LimbIK:
			limbs.append(c)


func get_limb(limb_name: StringName) -> LimbIK:
	for l in limbs:
		if l.limb_name == limb_name:
			return l
	return null


## Membros de um grupo ("arms", "legs").
func limbs_in_group(group: StringName) -> Array[LimbIK]:
	var out: Array[LimbIK] = []
	for l in limbs:
		if l.group == group:
			out.append(l)
	return out


## Liga ou desliga a IK de todos os membros do grupo.
func set_ik_group(group: StringName, on: bool) -> void:
	for l in limbs_in_group(group):
		l.ik_enabled = on


func is_ik_group_enabled(group: StringName) -> bool:
	var list := limbs_in_group(group)
	if list.is_empty():
		return false
	for l in list:
		if not l.ik_enabled:
			return false
	return true


func play_pose(pose_name: String, time := -1.0) -> void:
	animator.play_pose(pose_name, time)


func play_motion(motion_name: String) -> void:
	animator.play_motion(motion_name)


func stop_motion() -> void:
	animator.stop_motion()
