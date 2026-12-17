class_name EffectQueue
extends Node
## Fila de efeitos: roda um de cada vez e espera a animação de cada um.

signal effect_started(effect: EffectData, ctx: EffectContext)
## A fila esvaziou.
signal emptied

## Pausa extra entre um efeito e outro.
@export var gap: float = 0.08

var _items: Array[Dictionary] = []
var _running: bool = false


func push(effect: EffectData, ctx: EffectContext) -> void:
	_items.append({"effect": effect, "ctx": ctx})
	if not _running:
		_run()


## Põe todos os efeitos de uma carta na fila.
func push_card(card: CardData, ctx: EffectContext) -> void:
	for e in card.effects:
		if e:
			push(e, ctx)


func is_busy() -> bool:
	return _running


func clear() -> void:
	_items.clear()


func _run() -> void:
	_running = true
	while not _items.is_empty():
		var item: Dictionary = _items.pop_front()
		var e: EffectData = item.effect
		var ctx: EffectContext = item.ctx
		effect_started.emit(e, ctx)
		var wait := e.apply(ctx) + gap
		if wait > 0.0 and is_inside_tree():
			await get_tree().create_timer(wait).timeout
	_running = false
	emptied.emit()
