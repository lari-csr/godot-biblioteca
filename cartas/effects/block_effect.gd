class_name BlockEffect
extends EffectData
## Ganha escudo (absorve dano até o próximo turno de quem tem).


func apply(ctx: EffectContext) -> float:
	var r := receiver(ctx)
	if r and r.has_method("add_block"):
		r.add_block(amount)
	return 0.25


func describe() -> String:
	return "Ganha %d de escudo." % amount


func intent() -> Dictionary:
	return {"icon": "block", "value": amount}
