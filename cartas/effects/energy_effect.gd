class_name EnergyEffect
extends EffectData
## Ganha energia neste turno.


func apply(ctx: EffectContext) -> float:
	if ctx.game and ctx.game.has_method("gain_energy"):
		ctx.game.gain_energy(amount)
	return 0.15


func describe() -> String:
	return "Ganha %d de energia." % amount


func intent() -> Dictionary:
	return {"icon": "buff", "value": amount}
