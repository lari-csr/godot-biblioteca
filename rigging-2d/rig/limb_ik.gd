class_name LimbIK
extends Node2D
## Um membro de dois ossos (braço ou perna) com IK nativa
## (SkeletonModification2DTwoBoneIK). A posição DESTE nó é o alvo da IK:
## mova o nó e a mão/pé vai atrás.
## Ao ligar, o alvo começa onde a mão/pé está, então não há salto.
## Coloque como filho do CharacterRig (mesmo espaço das poses).

signal toggled(limb: LimbIK, on: bool)

## Nome usado nas poses e movimentos (ex.: "ArmR").
@export var limb_name: StringName = &"Limb"
## Grupo para ligar vários de uma vez (ex.: "arms", "legs").
@export var group: StringName = &""
@export var skeleton: RigSkeleton
@export var upper_bone: Bone2D
@export var lower_bone: Bone2D
## Mão ou pé (não entra na IK; só segue o antebraço/canela).
@export var end_bone: Bone2D
## Dobra para o outro lado (joelho para a frente, cotovelo para trás...).
@export var flip_bend := false
## Mantém o ângulo da mão/pé na tela enquanto a IK está ligada (pé reto no chão).
@export var keep_end_angle := false
@export var ik_enabled := false:
	set(v):
		if v != ik_enabled:
			ik_enabled = v
			_apply()

var _mod: SkeletonModification2DTwoBoneIK
var _end_angle := 0.0


func _ready() -> void:
	# Roda depois da IK do Skeleton2D (prioridade 0) para acertar o pé/mão.
	process_priority = 1
	_mod = SkeletonModification2DTwoBoneIK.new()
	_mod.flip_bend_direction = flip_bend
	skeleton.add_ik_modification(_mod)
	_mod.target_nodepath = skeleton.get_path_to(self)
	_mod.set_joint_one_bone2d_node(skeleton.get_path_to(upper_bone))
	_mod.set_joint_two_bone2d_node(skeleton.get_path_to(lower_bone))
	_mod.enabled = false
	_apply()


func _apply() -> void:
	if _mod == null:
		return
	if ik_enabled:
		snap_to_effector()
		if end_bone:
			_end_angle = end_bone.global_rotation
	_mod.enabled = ik_enabled
	skeleton.set_ik_control(bone_names(), ik_enabled)
	toggled.emit(self, ik_enabled)


## Ossos que a IK controla.
func bone_names() -> Array[StringName]:
	return [upper_bone.name, lower_bone.name]


## Põe o alvo onde a mão/pé está agora.
func snap_to_effector() -> void:
	global_position = effector_position()


## Ponta do membro (punho/tornozelo), em coordenadas globais.
func effector_position() -> Vector2:
	return lower_bone.to_global(Vector2(lower_bone.get_length(), 0))


## Ombro/quadril, em coordenadas globais.
func root_position() -> Vector2:
	return upper_bone.global_position


## Alcance máximo (soma dos dois ossos, na escala global).
func reach() -> float:
	var s := absf(upper_bone.global_scale.x)
	return (upper_bone.get_length() + lower_bone.get_length()) * s


func is_in_reach() -> bool:
	return root_position().distance_to(global_position) <= reach() + 0.5


func _process(_delta: float) -> void:
	if ik_enabled and keep_end_angle and end_bone:
		end_bone.global_rotation = _end_angle
