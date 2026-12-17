class_name ReachMotion
extends RigMotion
## Movimento de um membro só por IK: o alvo do membro anda num círculo
## (ou oval) e a IK calcula os ângulos do braço ou da perna.

## Membro que se mexe (precisa estar em uses_ik também).
@export var limb: StringName = &"ArmR"
## Centro e raios do caminho, no espaço do CharacterRig.
@export var center := Vector2(70, -150)
@export var radius := Vector2(40, 30)
## Voltas por segundo.
@export var frequency := 0.5


func sample(time: float) -> RigPose:
	var p := RigPose.new()
	var a := time * frequency * TAU
	p.ik_targets[limb] = center + Vector2(cos(a) * radius.x, sin(a) * radius.y)
	return p
