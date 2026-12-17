class_name WalkMotion
extends RigMotion
## Caminhada no lugar (personagem de perfil): pernas alternadas, joelho dobra
## quando a perna vai para a frente, braços ao contrário das pernas e o quadril
## sobe e desce. Os nomes dos ossos são exportados para servir a outros rigs.

## Segundos por passo completo (duas passadas).
@export var cycle_time := 1.1
@export var thigh_swing := 28.0
@export var knee_bend := 50.0
@export var arm_swing := 24.0
@export var elbow_bend := 25.0
## Quanto o quadril desce no meio da passada (px).
@export var bob := 4.0
@export var lean := 4.0

@export_group("Ossos")
@export var thigh_a: StringName = &"ThighR"
@export var shin_a: StringName = &"ShinR"
@export var foot_a: StringName = &"FootR"
@export var thigh_b: StringName = &"ThighL"
@export var shin_b: StringName = &"ShinL"
@export var foot_b: StringName = &"FootL"
@export var arm_a: StringName = &"UpperArmR"
@export var forearm_a: StringName = &"ForearmR"
@export var arm_b: StringName = &"UpperArmL"
@export var forearm_b: StringName = &"ForearmL"
@export var spine: StringName = &"Spine"


func sample(time: float) -> RigPose:
	var p := RigPose.new()
	var phase := TAU * time / cycle_time
	_leg(p, phase, thigh_a, shin_a, foot_a)
	_leg(p, phase + PI, thigh_b, shin_b, foot_b)
	# Braço vai para a frente junto com a perna do outro lado.
	_arm(p, phase + PI, arm_a, forearm_a)
	_arm(p, phase, arm_b, forearm_b)
	p.angles[spine] = lean
	p.root_offset = Vector2(0, bob * absf(sin(phase)))
	return p


func _leg(p: RigPose, phase: float, thigh: StringName, shin: StringName, foot: StringName) -> void:
	# Negativo = anti-horário = para a frente (perfil virado para a direita).
	var t := -sin(phase) * thigh_swing
	# O joelho dobra enquanto a perna avança (cos > 0).
	var s := 4.0 + knee_bend * maxf(cos(phase), 0.0)
	p.angles[thigh] = t
	p.angles[shin] = s
	p.angles[foot] = -(t + s) * 0.8  # mantém o pé quase reto


func _arm(p: RigPose, phase: float, arm: StringName, forearm: StringName) -> void:
	p.angles[arm] = -sin(phase) * arm_swing
	p.angles[forearm] = -10.0 - elbow_bend * maxf(-sin(phase), 0.0)
