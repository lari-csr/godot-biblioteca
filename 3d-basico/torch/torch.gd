class_name Torch
extends Node3D
## Tocha: luz que tremula + partículas de fogo. Acende/apaga com E (se tiver Interactable).

@export var light: OmniLight3D
@export var fire: CPUParticles3D
@export var interactable: Interactable  ## opcional
@export var lit := true: set = set_lit
@export var base_energy := 2.0
@export var flicker_amount := 0.3  ## 0 = luz parada
@export var flicker_speed := 9.0

var _noise := FastNoiseLite.new()
var _t := 0.0


func _ready() -> void:
	_t = randf() * 100.0  # cada tocha tremula diferente
	if interactable:
		interactable.interacted.connect(func(_by: Node) -> void: set_lit(not lit))
	set_lit(lit)


func _process(delta: float) -> void:
	if lit and light:
		_t += delta * flicker_speed
		light.light_energy = base_energy * (1.0 + _noise.get_noise_1d(_t * 10.0) * flicker_amount)


func set_lit(value: bool) -> void:
	lit = value
	if not is_node_ready():
		return
	light.visible = value
	fire.emitting = value
	if interactable:
		interactable.prompt = "Apagar tocha" if value else "Acender tocha"


# --- Save (a fase chama; o objeto só diz o que guardar) ---

func save_state() -> Dictionary:
	return {"lit": lit}


func load_state(d: Dictionary) -> void:
	set_lit(d.get("lit", lit))
