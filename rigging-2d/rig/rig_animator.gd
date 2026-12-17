class_name RigAnimator
extends Node
## Aplica poses e animações ao RigSkeleton, a cada frame, em camadas:
##   1. pose base (RigPose), com transição suave da pose anterior;
##   2. movimento (RigMotion) por cima, entrando e saindo aos poucos (fade);
##   3. ajuste manual (graus somados, usado pelo controle de articulações).
## Ossos controlados por uma IK ligada ficam de fora. Ao desligar a IK,
## o membro volta para a pose numa transição (sem salto).
## Roda antes da IK nativa (process_priority = -1).

signal pose_changed(pose: RigPose)
signal transition_finished(pose: RigPose)
signal motion_started(motion: RigMotion)
signal motion_stopped(motion: RigMotion)

@export var skeleton: RigSkeleton
@export var limbs: Array[LimbIK] = []
@export var poses: Array[RigPose] = []
@export var motions: Array[RigMotion] = []
## Pose ao começar (nome). Vazio = a primeira da lista.
@export var default_pose := ""
## Duração das transições entre poses (s).
@export var transition_time := 0.4
## Tempo para um movimento entrar ou sair (s).
@export var motion_fade := 0.3
@export var playing := true

var current_pose: RigPose
var current_motion: RigMotion
var motion_time := 0.0
var motion_paused := false

var _from := RigPose.new()
var _transition_t := 1.0
var _transition_len := 0.4
var _transition_done := true
var _last_base := RigPose.new()
var _motion_weight := 0.0
var _motion_stopping := false
var _manual: Dictionary[StringName, float] = {}
var _auto_ik: Array[LimbIK] = []  # membros ligados pelo movimento (desliga no fim)
var _anchor: Dictionary[StringName, Vector2] = {}  # onde o alvo estava quando o movimento começou


func _ready() -> void:
	process_priority = -1
	for l in limbs:
		l.toggled.connect(_on_limb_toggled)
	var start := get_pose(default_pose) if default_pose != "" else (poses[0] if not poses.is_empty() else RigPose.new())
	current_pose = start
	_from = start
	_last_base = start


# --- Poses ---

func pose_names() -> PackedStringArray:
	var out := PackedStringArray()
	for p in poses:
		out.append(p.pose_name)
	return out


func get_pose(pose_name: String) -> RigPose:
	for p in poses:
		if p.pose_name == pose_name:
			return p
	return null


## Vai para a pose com transição suave. time < 0 = transition_time.
func play_pose(pose: Variant, time := -1.0) -> void:
	var p: RigPose = pose if pose is RigPose else get_pose(str(pose))
	if p == null:
		push_warning("RigAnimator: pose não encontrada: %s" % str(pose))
		return
	_start_transition(_last_base, p, time)
	pose_changed.emit(p)


func is_transitioning() -> bool:
	return not _transition_done


## Progresso da transição atual (0 a 1).
func transition_progress() -> float:
	return clampf(_transition_t / maxf(_transition_len, 0.001), 0.0, 1.0)


func _start_transition(from: RigPose, to: RigPose, time: float) -> void:
	_from = from
	current_pose = to
	_transition_len = transition_time if time < 0.0 else time
	_transition_t = 0.0
	_transition_done = false


# --- Movimentos ---

func motion_names() -> PackedStringArray:
	var out := PackedStringArray()
	for m in motions:
		out.append(m.motion_name)
	return out


func get_motion(motion_name: String) -> RigMotion:
	for m in motions:
		if m.motion_name == motion_name:
			return m
	return null


## Toca um movimento (troca o atual). Liga a IK dos membros que ele usa.
func play_motion(motion: Variant) -> void:
	var m: RigMotion = motion if motion is RigMotion else get_motion(str(motion))
	if m == null:
		push_warning("RigAnimator: movimento não encontrado: %s" % str(motion))
		return
	if current_motion and current_motion != m:
		_finish_motion()
	current_motion = m
	motion_time = 0.0
	motion_paused = false
	_motion_stopping = false
	_motion_weight = 0.0
	for l in limbs:
		if m.uses_ik.has(l.limb_name):
			if not l.ik_enabled:
				_auto_ik.append(l)
				l.ik_enabled = true
			_anchor[l.limb_name] = l.position
	motion_started.emit(m)


## Para o movimento (sai aos poucos, em motion_fade segundos).
func stop_motion() -> void:
	if current_motion and not _motion_stopping:
		_motion_stopping = true


## Recomeça o movimento atual do início.
func restart_motion() -> void:
	if current_motion:
		play_motion(current_motion)


func set_motion_paused(paused: bool) -> void:
	motion_paused = paused


func is_motion_playing() -> bool:
	return current_motion != null and not _motion_stopping


func _finish_motion() -> void:
	var m := current_motion
	current_motion = null
	_motion_weight = 0.0
	_motion_stopping = false
	for l in _auto_ik:
		l.ik_enabled = false
	_auto_ik.clear()
	_anchor.clear()
	motion_stopped.emit(m)


# --- Ajuste manual ---

## Soma um ajuste (graus) por cima da pose: usado para girar uma articulação à mão.
func set_manual_offset(bone: StringName, degrees: float) -> void:
	if is_zero_approx(degrees):
		_manual.erase(bone)
	else:
		_manual[bone] = degrees


func get_manual_offset(bone: StringName) -> float:
	return _manual.get(bone, 0.0)


func clear_manual_offsets() -> void:
	_manual.clear()


# --- A cada frame ---

func _process(delta: float) -> void:
	if not playing or skeleton == null:
		return
	# 1. Pose base, com transição.
	_transition_t += delta
	var k := transition_progress()
	var base := RigPose.blend(_from, current_pose, ease(k, -2.0))  # ease-in-out
	_last_base = base
	if k >= 1.0 and not _transition_done:
		_transition_done = true
		transition_finished.emit(current_pose)
	var final := base
	# 2. Movimento por cima.
	var w := 0.0
	var m: RigPose = null
	if current_motion:
		if not motion_paused:
			motion_time += delta * current_motion.speed
		var fade := delta / maxf(motion_fade, 0.001)
		_motion_weight = move_toward(_motion_weight, 0.0 if _motion_stopping else 1.0, fade)
		w = ease(_motion_weight, -2.0)
		m = current_motion.sample(motion_time)
		var done := not current_motion.loop and motion_time >= current_motion.duration
		if (_motion_stopping and _motion_weight <= 0.0) or done:
			_finish_motion()
			m = null
	if m:
		final = RigPose.new()
		final.angles = base.angles.duplicate()
		for b: StringName in m.angles:
			final.angles[b] = lerpf(base.get_angle(b), m.angles[b], w)
		final.root_offset = base.root_offset + m.root_offset * w
	# 3. Aplica: ângulos (menos os da IK) + ajuste manual, raiz e alvos.
	for b in skeleton.bone_names():
		if not skeleton.is_ik_controlled(b):
			skeleton.set_offset(b, final.get_angle(b) + get_manual_offset(b))
	skeleton.set_root_offset(final.root_offset)
	_apply_targets(current_pose, m, w, k)


func _apply_targets(pose: RigPose, m: RigPose, w: float, k: float) -> void:
	for l in limbs:
		if not l.ik_enabled:
			continue
		var want := l.position
		if pose.ik_targets.has(l.limb_name):
			want = want.lerp(pose.ik_targets[l.limb_name], k)
		if m and m.ik_targets.has(l.limb_name):
			var anchor: Vector2 = _anchor.get(l.limb_name, l.position)
			want = anchor.lerp(m.ik_targets[l.limb_name], w)
		l.position = want


func _on_limb_toggled(limb: LimbIK, on: bool) -> void:
	if on:
		return
	# A IK soltou o membro: a pose recomeça dos ângulos em que a IK deixou.
	# Parte da base atual (não de _last_base): se outro membro soltou neste
	# mesmo frame, a transição dele já está em _from e não pode se perder.
	var from := RigPose.blend(_from, current_pose, ease(transition_progress(), -2.0))
	for b in limb.bone_names():
		from.angles[b] = skeleton.get_offset(b) - get_manual_offset(b)
	_start_transition(from, current_pose, -1.0)
