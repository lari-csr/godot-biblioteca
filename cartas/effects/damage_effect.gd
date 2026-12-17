class_name DamageEffect
extends EffectData
## Causa dano (o escudo absorve primeiro).


func default_who() -> Who:
	return Who.TARGET


func apply(ctx: EffectContext) -> float:
	var r := receiver(ctx)
	if r and r.has_method("take_damage"):
		r.take_damage(amount)
	return 0.35


func describe() -> String:
	return "Causa %d de dano." % amount if on_target() else "Você perde %d de vida." % amount


func intent() -> Dictionary:
	return {"icon": "attack", "value": amount}
