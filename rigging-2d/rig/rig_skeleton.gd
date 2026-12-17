class_name RigSkeleton
extends Skeleton2D
## Esqueleto do rig: acha os Bone2D por nome, guarda a rotação de descanso
## (Bone2D.rest) e aplica desvios em graus com limites por articulação.
## Também guarda a pilha de IK nativa (SkeletonModificationStack2D) dos membros.
##
## Convenção: cada osso aponta para o seu +x local; um desvio de 0° é o descanso.

## Um desvio mudou por set_offset() (para UI e debug).
signal bone_rotated(bone: StringName, degrees: float)

## Osso raiz (quadril). Vazio = o primeiro Bone2D filho.
@export var root_bone: Bone2D
## Limites de cada articulação, em graus a partir do descanso: (mínimo, máximo).
## Osso fora da lista gira livre. A IK nativa não respeita estes limites.
@export var joint_limits: Dictionary[StringName, Vector2] = {}

var _bones: Dictionary[StringName, Bone2D] = {}
var _order: Array[StringName] = []
var _ik_owned: Dictionary[StringName, bool] = {}
var _stack: SkeletonModificationStack2D


func _ready() -> void:
	_collect()


func _collect() -> void:
	if not _order.is_empty():
		return
	for i in get_bone_count():
		var b := get_bone(i)
		_bones[b.name] = b
		_order.append(b.name)
	if root_bone == null and not _order.is_empty():
		root_bone = _bones[_order[0]]


## Nomes dos ossos, na ordem da hierarquia.
func bone_names() -> Array[StringName]:
	_collect()
	return _order.duplicate()


## Osso pelo nome (null se não existir).
func find_rig_bone(bone: StringName) -> Bone2D:
	_collect()
	return _bones.get(bone)


## Desvio atual do osso em graus (rotação - rotação de descanso).
func get_offset(bone: StringName) -> float:
	var b := find_rig_bone(bone)
	if b == null:
		return 0.0
	return rad_to_deg(angle_difference(b.rest.get_rotation(), b.rotation))


## Aplica um desvio (graus), respeitando o limite da articulação. Devolve o valor aplicado.
func set_offset(bone: StringName, degrees: float) -> float:
	var b := find_rig_bone(bone)
	if b == null:
		return 0.0
	var d := clamp_offset(bone, degrees)
	b.rotation = b.rest.get_rotation() + deg_to_rad(d)
	bone_rotated.emit(bone, d)
	return d


func clamp_offset(bone: StringName, degrees: float) -> float:
	if joint_limits.has(bone):
		var l: Vector2 = joint_limits[bone]
		return clampf(degrees, l.x, l.y)
	return degrees


## Move o osso raiz a partir da posição de descanso (agachar, balanço da caminhada).
func set_root_offset(offset: Vector2) -> void:
	_collect()
	if root_bone:
		root_bone.position = root_bone.rest.origin + offset


func get_root_offset() -> Vector2:
	_collect()
	return root_bone.position - root_bone.rest.origin if root_bone else Vector2.ZERO


## Volta todos os ossos ao descanso.
func reset_to_rest() -> void:
	_collect()
	for n in _order:
		_bones[n].apply_rest()


## Ponta do osso (início + comprimento ao longo do +x local), em coordenadas globais.
func bone_tip(bone: StringName) -> Vector2:
	var b := find_rig_bone(bone)
	return b.to_global(Vector2(b.get_length(), 0)) if b else Vector2.ZERO


# --- IK ---

## Põe uma modificação de IK na pilha nativa (cria a pilha na primeira vez).
func add_ik_modification(mod: SkeletonModification2D) -> void:
	if _stack == null:
		_stack = SkeletonModificationStack2D.new()
		set_modification_stack(_stack)
		_stack.enabled = true
	_stack.add_modification(mod)


## Marca os ossos como controlados pela IK (o animador deixa de girá-los).
func set_ik_control(bones: Array[StringName], on: bool) -> void:
	for n in bones:
		if on:
			_ik_owned[n] = true
		else:
			_ik_owned.erase(n)


func is_ik_controlled(bone: StringName) -> bool:
	return _ik_owned.has(bone)
