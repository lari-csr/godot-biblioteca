extends Control
## Painel da demo: só liga os controles da tela ao RigController e ao rig.
## Não tem lógica de rig; tudo passa pelos métodos públicos e sinais.

@export var rig: CharacterRig
@export var controller: RigController

@onready var _joint: OptionButton = %JointSelect
@onready var _slider: HSlider = %AngleSlider
@onready var _angle_value: Label = %AngleValue
@onready var _joint_status: Label = %JointStatus
@onready var _show_bones: CheckButton = %ShowSkeleton
@onready var _ik_arms: CheckButton = %IKArms
@onready var _ik_legs: CheckButton = %IKLegs
@onready var _ik_status: Label = %IKStatus
@onready var _pose_buttons: HFlowContainer = %PoseButtons
@onready var _transition: HSlider = %TransitionSlider
@onready var _transition_value: Label = %TransitionValue
@onready var _transition_bar: ProgressBar = %TransitionBar
@onready var _pose_status: Label = %PoseStatus
@onready var _motion_buttons: HFlowContainer = %MotionButtons
@onready var _pause: Button = %PauseMotion
@onready var _motion_status: Label = %MotionStatus

var _names: Array[StringName] = []


func _ready() -> void:
	var anim := rig.animator
	_names = rig.skeleton.bone_names()
	for n in _names:
		_joint.add_item(String(n))
	_joint.item_selected.connect(func(i: int) -> void: controller.select_bone(_names[i]))
	_slider.value_changed.connect(controller.set_selected_offset)
	%ResetManual.pressed.connect(controller.clear_manual)
	controller.selection_changed.connect(_on_selection_changed)
	controller.manual_offset_changed.connect(func(_b: StringName, d: float) -> void: _slider.set_value_no_signal(d))

	_show_bones.button_pressed = controller.is_skeleton_visible()
	_show_bones.toggled.connect(controller.set_skeleton_visible)
	controller.skeleton_visibility_changed.connect(_show_bones.set_pressed_no_signal)
	_ik_arms.toggled.connect(func(on: bool) -> void: controller.set_ik_group(&"arms", on))
	_ik_legs.toggled.connect(func(on: bool) -> void: controller.set_ik_group(&"legs", on))

	# Um botão por pose e por movimento (vêm do RigAnimator).
	for p in anim.pose_names():
		_add_button(_pose_buttons, p, func() -> void: anim.play_pose(p))
	for m in anim.motion_names():
		_add_button(_motion_buttons, m, func() -> void: anim.play_motion(m))
	%StopMotion.pressed.connect(anim.stop_motion)
	%RestartMotion.pressed.connect(func() -> void:
		anim.restart_motion()
		_pause.set_pressed_no_signal(false))
	_pause.toggled.connect(anim.set_motion_paused)
	_transition.value = anim.transition_time
	_transition.value_changed.connect(func(v: float) -> void: anim.transition_time = v)


func _add_button(parent: Container, text: String, action: Callable) -> void:
	var b := Button.new()
	b.text = text
	b.focus_mode = Control.FOCUS_NONE
	b.pressed.connect(action)
	parent.add_child(b)


func _on_selection_changed(bone: StringName) -> void:
	_joint.select(_names.find(bone))
	_slider.set_value_no_signal(controller.get_selected_offset())


## Indicadores de estado (atualizados a cada frame).
func _process(_delta: float) -> void:
	var anim := rig.animator
	var sk := rig.skeleton
	var b := controller.selected_bone
	var manual := controller.get_selected_offset()
	_angle_value.text = "%+d°" % roundi(manual)
	var limit := sk.joint_limits.get(b, Vector2(-180, 180)) as Vector2
	var state := "presa pela IK (girar não faz efeito)" if controller.selected_is_ik() else "livre"
	_joint_status.text = "%s: %+.0f° do descanso (ajuste %+.0f°)\nlimite %d° a %d° · %s" % [b, sk.get_offset(b), manual, limit.x, limit.y, state]

	_ik_arms.set_pressed_no_signal(rig.is_ik_group_enabled(&"arms"))
	_ik_legs.set_pressed_no_signal(rig.is_ik_group_enabled(&"legs"))
	var on := PackedStringArray()
	for l in rig.limbs:
		if l.ik_enabled:
			on.append(String(l.limb_name) + ("" if l.is_in_reach() else " (fora do alcance)"))
	_ik_status.text = "Ligada: " + (", ".join(on) if not on.is_empty() else "nenhum") + \
		("\nArrastando: " + String(controller.dragging.limb_name) if controller.dragging else "")

	_transition_value.text = "%.2f s" % anim.transition_time
	_transition_bar.value = anim.transition_progress()
	_pose_status.text = "Pose: %s%s" % [anim.current_pose.pose_name, " (em transição)" if anim.is_transitioning() else ""]

	if anim.current_motion:
		var st := "pausada" if anim.motion_paused else ("parando" if not anim.is_motion_playing() else "tocando")
		_motion_status.text = "Animação: %s · %s · %.1f s" % [anim.current_motion.motion_name, st, anim.motion_time]
	else:
		_motion_status.text = "Animação: nenhuma"
