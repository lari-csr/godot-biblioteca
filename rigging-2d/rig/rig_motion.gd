class_name RigMotion
extends Resource
## Base das animações procedurais. Cada tipo sobrescreve sample(tempo) e
## devolve uma RigPose com só os ossos (e alvos de IK) que ele mexe.
## O RigAnimator mistura o resultado por cima da pose atual.

@export var motion_name := "Movimento"
## Multiplica o tempo (2 = duas vezes mais rápido).
@export var speed := 1.0
@export var loop := true
## Duração (s) quando não repete.
@export var duration := 2.0
## Membros (LimbIK.limb_name) que precisam de IK ligada enquanto toca.
@export var uses_ik: Array[StringName] = []


## Pose no tempo dado (segundos, já multiplicado por speed). Sobrescreva.
func sample(_time: float) -> RigPose:
	return RigPose.new()
