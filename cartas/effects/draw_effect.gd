class_name DrawEffect
extends EffectData
## Compra cartas.


func apply(ctx: EffectContext) -> float:
	if ctx.game and ctx.game.has_method("draw_cards"):
		ctx.game.draw_cards(amount)
	return 0.15 * amount


func describe() -> String:
	return "Compra 1 carta." if amount == 1 else "Compra %d cartas." % amount


func intent() -> Dictionary:
	return {"icon": "buff", "value": amount}
