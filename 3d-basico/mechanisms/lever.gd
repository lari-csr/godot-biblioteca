class_name Lever
extends Node3D
## Alavanca liga/desliga com E. Avisa pelo sinal `toggled`.

signal toggled(on: bool)

@export var interactable: Interactable
@export var handle: Node3D  ## parte que gira
@export var on := false
@export var angle_deg := 40.0

var _tween: Tween


func _ready() -> void:
	interactable.interacted.connect(func(_by: Node) -> void: set_on(not on))
	_apply(true)


func set_on(value: bool) -> void:
	on = value
	_apply(false)
	toggled.emit(on)


func _apply(instant: bool) -> void:
	interactable.prompt = "Desligar alavanca" if on else "Ligar alavanca"
	var goal := deg_to_rad(-angle_deg if on else angle_deg)
	if _tween:
		_tween.kill()
	if instant:
		handle.rotation.x = goal
	else:
		_tween = create_tween().set_trans(Tween.TRANS_BACK)
		_tween.tween_property(handle, "rotation:x", goal, 0.25)


# --- Save (a fase chama; o objeto só diz o que guardar) ---

func save_state() -> Dictionary:
	return {"on": on}


func load_state(d: Dictionary) -> void:
	on = d.get("on", on)
	_apply(true)
	toggled.emit(on)
