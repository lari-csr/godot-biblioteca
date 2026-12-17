class_name RigPose
extends Resource
## Uma pose do rig. Os ângulos são DESVIOS em graus a partir da posição de
## descanso de cada osso (Bone2D.rest): 0 = descanso, positivo = horário na tela.
## Assim a mesma pose serve para personagens de proporções diferentes.

@export var pose_name := "Pose"
## Desvio de cada osso (graus). Osso fora da lista = 0 (descanso).
@export var angles: Dictionary[StringName, float] = {}
## Deslocamento do osso raiz (quadril), em pixels, no espaço do esqueleto.
@export var root_offset := Vector2.ZERO
## Alvos de IK (espaço do CharacterRig) para membros com IK ligada. Ex.: {"ArmR": Vector2(60, -120)}.
@export var ik_targets: Dictionary[StringName, Vector2] = {}


## Desvio do osso (0 se a pose não fala dele).
func get_angle(bone: StringName) -> float:
	return angles.get(bone, 0.0)


func has_angle(bone: StringName) -> bool:
	return angles.has(bone)


## Mistura duas poses (t = 0 → a, t = 1 → b). Ossos ausentes contam como 0.
static func blend(a: RigPose, b: RigPose, t: float) -> RigPose:
	var out := RigPose.new()
	for k: StringName in a.angles:
		out.angles[k] = lerpf(a.angles[k], b.get_angle(k), t)
	for k: StringName in b.angles:
		if not out.angles.has(k):
			out.angles[k] = lerpf(0.0, b.angles[k], t)
	out.root_offset = a.root_offset.lerp(b.root_offset, t)
	return out
