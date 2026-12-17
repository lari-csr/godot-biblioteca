class_name Stamina
extends Node
## Fôlego: ações gastam (spend), e ele volta sozinho depois de um tempo sem gastar.
## Volta mais rápido com o dono parado (quem usa avisa com set_resting).

signal changed(current: float, maximum: float)
## Tentou gastar sem ter o bastante.
signal exhausted

@export var max_stamina: float = 100.0
## Pontos por segundo ao recuperar parado.
@export var regen_rate: float = 45.0
## Fração da recuperação andando (0 = só recupera parado).
@export_range(0.0, 1.0) var moving_regen: float = 0.35
## Espera depois de gastar até começar a voltar.
@export var regen_delay: float = 0.6

var current: float
var _delay: float = 0.0
var _resting: bool = true


func _ready() -> void:
	current = max_stamina


func _physics_process(delta: float) -> void:
	if _delay > 0.0:
		_delay -= delta
		return
	if current < max_stamina:
		var rate := regen_rate * (1.0 if _resting else moving_regen)
		current = minf(max_stamina, current + rate * delta)
		changed.emit(current, max_stamina)


func can_spend(amount: float) -> bool:
	return current >= amount


## Gasta se tiver. Retorna false (e avisa exhausted) se não tiver.
func spend(amount: float) -> bool:
	if amount <= 0.0:
		return true
	if current < amount:
		exhausted.emit()
		return false
	current -= amount
	_delay = regen_delay
	changed.emit(current, max_stamina)
	return true


## Gasta o quanto tiver (bloqueio pesado). Retorna quanto faltou.
func drain(amount: float) -> float:
	var missing := maxf(0.0, amount - current)
	current = maxf(0.0, current - amount)
	_delay = regen_delay
	changed.emit(current, max_stamina)
	return missing


## Parado recupera mais rápido.
func set_resting(value: bool) -> void:
	_resting = value


func ratio() -> float:
	return current / max_stamina


func refill() -> void:
	current = max_stamina
	changed.emit(current, max_stamina)
