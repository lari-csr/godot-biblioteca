class_name WaveMotion
extends RigMotion
## Aceno: o braço sobe e o antebraço balança de um lado para o outro.

@export var arm: StringName = &"UpperArmR"
@export var forearm: StringName = &"ForearmR"
@export var hand: StringName = &"HandR"
## Desvio do braço (graus): -150 = levantado à frente.
@export var arm_angle := -150.0
@export var forearm_angle := -35.0
## Abertura do balanço do antebraço e acenos por segundo.
@export var swing := 30.0
@export var frequency := 1.8


func sample(time: float) -> RigPose:
	var p := RigPose.new()
	var s := sin(time * frequency * TAU)
	p.angles[arm] = arm_angle + s * 4.0
	p.angles[forearm] = forearm_angle + s * swing
	p.angles[hand] = s * 12.0
	return p
