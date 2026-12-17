class_name Door3D
extends Node3D
## Porta: a folha (AnimatableBody3D) gira na dobradiça ou desliza.
## Abra com E (se tiver Interactable e não estiver trancada) ou por sinal.

signal opened
signal closed

@export var leaf: AnimatableBody3D  ## folha da porta; a origem dela é a dobradiça
@export var interactable: Interactable  ## opcional
@export var open_angle_deg := 100.0
@export var slide := Vector3.ZERO  ## diferente de zero: desliza em vez de girar
@export var duration := 0.6
@export var start_open := false
@export var locked := false  ## trancada: só abre por sinal (alavanca, placa...)

var is_open := false
var _tween: Tween
var _closed_pos: Vector3


func _ready() -> void:
	_closed_pos = leaf.position
	if interactable:
		interactable.interacted.connect(func(_by: Node) -> void: toggle())
	set_open(start_open, true)


func set_open(value: bool, instant := false) -> void:
	is_open = value
	if interactable:
		interactable.enabled = not locked
		interactable.prompt = "Fechar" if value else "Abrir"
	if _tween:
		_tween.kill()
	var prop := "position" if slide != Vector3.ZERO else "rotation:y"
	var goal: Variant = (_closed_pos + slide if value else _closed_pos) if slide != Vector3.ZERO \
		else (deg_to_rad(open_angle_deg) if value else 0.0)
	if instant:
		leaf.set_indexed(prop, goal)
	else:
		_tween = create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS).set_trans(Tween.TRANS_SINE)
		_tween.tween_property(leaf, prop, goal, duration)
	if value:
		opened.emit()
	else:
		closed.emit()


func toggle() -> void:
	set_open(not is_open)


func open() -> void:
	set_open(true)


func close() -> void:
	set_open(false)


# --- Save (a fase chama; o objeto só diz o que guardar) ---

func save_state() -> Dictionary:
	return {"open": is_open, "locked": locked}


func load_state(d: Dictionary) -> void:
	locked = d.get("locked", locked)
	set_open(d.get("open", is_open), true)
