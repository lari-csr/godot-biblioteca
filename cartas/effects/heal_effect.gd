class_name HealEffect
extends EffectData
## Recupera vida (até o máximo).


func apply(ctx: EffectContext) -> float:
	var r := receiver(ctx)
	if r and r.has_method("heal"):
		r.heal(amount)
	return 0.3


func describe() -> String:
	return "Recupera %d de vida." % amount


func intent() -> Dictionary:
	return {"icon": "heal", "value": amount}
